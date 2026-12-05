defmodule EnfermedadesAppWeb.Api.UserApiRouterTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Plug.Conn

  alias EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException
  alias EnfermedadesApp.Infrastructure.Security.Guardian
  alias EnfermedadesAppWeb.{ApiSpec, Router}

  defmodule InMemoryApiRepo do
    @behaviour EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort

    def start_link(_opts), do: Agent.start_link(fn -> %{next_id: 1, users: %{}} end)
    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

    defp repo, do: Process.get(:api_router_test_repo)

    @impl true
    def create(user) do
      Agent.get_and_update(repo(), fn state ->
        id = user.id || state.next_id
        saved = %{user | id: id}

        {{:ok, saved},
         %{state | next_id: max(state.next_id, id + 1), users: Map.put(state.users, id, saved)}}
      end)
    end

    @impl true
    def get_by_id(id) do
      parsed = parse_id(id)

      Agent.get(repo(), fn state ->
        case Map.get(state.users, parsed) do
          nil -> {:error, UserNotFoundException.exception(id: id)}
          user -> {:ok, user}
        end
      end)
    end

    @impl true
    def get_by_email(email) do
      Agent.get(repo(), fn state ->
        case Enum.find(Map.values(state.users), &(&1.email == email)) do
          nil -> {:error, UserNotFoundException.exception(email: email)}
          user -> {:ok, user}
        end
      end)
    end

    @impl true
    def list(filters) do
      Agent.get(repo(), fn state ->
        users =
          state.users
          |> Map.values()
          |> Enum.sort_by(& &1.id)

        offset = Map.get(filters, :offset, 0)
        limit = Map.get(filters, :limit, 20)
        {:ok, users |> Enum.drop(offset) |> Enum.take(limit)}
      end)
    end

    @impl true
    def update(user) do
      Agent.get_and_update(repo(), fn state ->
        if Map.has_key?(state.users, user.id) do
          {{:ok, user}, %{state | users: Map.put(state.users, user.id, user)}}
        else
          {{:error, UserNotFoundException.exception(id: user.id)}, state}
        end
      end)
    end

    @impl true
    def delete(id) do
      parsed = parse_id(id)

      Agent.get_and_update(repo(), fn state ->
        if Map.has_key?(state.users, parsed) do
          {:ok, %{state | users: Map.delete(state.users, parsed)}}
        else
          {{:error, UserNotFoundException.exception(id: id)}, state}
        end
      end)
    end

    @impl true
    def exists_by_email?(email) do
      Agent.get(repo(), fn state ->
        Enum.any?(Map.values(state.users), &(&1.email == email))
      end)
    end

    defp parse_id(id) when is_integer(id), do: id

    defp parse_id(id) when is_binary(id) do
      case Integer.parse(id) do
        {int, ""} -> int
        _ -> id
      end
    end

    defp parse_id(id), do: id
  end

  defmodule FakeHasher do
    @behaviour EnfermedadesApp.Domain.Users.Ports.PasswordHasherPort
    @impl true
    def hash_password(raw), do: "hashed:" <> raw <> ":1234567890"
    @impl true
    def verify_password(raw, hash), do: hash_password(raw) == hash
  end

  setup do
    repo = start_supervised!(InMemoryApiRepo)
    Process.put(:api_router_test_repo, repo)

    prev_repo = Application.get_env(:enfermedades_app, :user_repository_adapter)
    prev_read = Application.get_env(:enfermedades_app, :user_read_query_adapter)
    prev_hasher = Application.get_env(:enfermedades_app, :password_hasher_adapter)
    prev_guardian = Application.get_env(:enfermedades_app, Guardian, [])

    Application.put_env(:enfermedades_app, :user_repository_adapter, InMemoryApiRepo)
    Application.put_env(:enfermedades_app, :user_read_query_adapter, nil)
    Application.put_env(:enfermedades_app, :password_hasher_adapter, FakeHasher)

    unless Keyword.has_key?(prev_guardian, :secret_key) do
      Application.put_env(
        :enfermedades_app,
        Guardian,
        Keyword.put(
          prev_guardian,
          :secret_key,
          "test_secret_key_for_guardian_must_be_long_enough_2026_1234567890"
        )
      )
    end

    on_exit(fn ->
      restore_env(:user_repository_adapter, prev_repo)
      restore_env(:user_read_query_adapter, prev_read)
      restore_env(:password_hasher_adapter, prev_hasher)
      Application.put_env(:enfermedades_app, Guardian, prev_guardian)
    end)

    :ok
  end

  defp restore_env(key, nil), do: Application.delete_env(:enfermedades_app, key)
  defp restore_env(key, value), do: Application.put_env(:enfermedades_app, key, value)

  defp dispatch(conn) do
    conn
    |> CORSPlug.call(CORSPlug.init([]))
    |> case do
      %{halted: true} = halted -> halted
      conn -> Router.call(conn, Router.init([]))
    end
  end

  describe "OpenApiSpec & CORS" do
    test "generates OpenAPI spec with bearerAuth and user routes, and serves /api/openapi" do
      spec = ApiSpec.spec()
      assert spec.info.title == "Enfermedades & Users API"
      assert Map.has_key?(spec.components.securitySchemes, "bearerAuth")
      assert Map.has_key?(spec.paths, "/api/users")
      assert Map.has_key?(spec.paths, "/api/users/login")
      assert Map.has_key?(spec.paths, "/api/users/{id}")

      conn =
        build_conn(:get, "/api/openapi")
        |> put_req_header("accept", "application/json")
        |> dispatch()

      assert conn.status == 200
      body = Jason.decode!(conn.resp_body)
      assert body["openapi"] == "3.0.0"
      assert Map.has_key?(body["paths"], "/api/users")

      preflight =
        build_conn(:options, "/api/users")
        |> put_req_header("origin", "http://localhost:4000")
        |> put_req_header("access-control-request-method", "POST")
        |> dispatch()

      assert preflight.status == 204
      assert get_resp_header(preflight, "access-control-allow-origin") == ["*"]
    end
  end

  describe "Routed Users API with Guardian JWT & RBAC" do
    test "enforces authentication and admin role across routed CRUDL endpoints" do
      # Unauthenticated GET /api/users -> 401
      unauth =
        build_conn(:get, "/api/users")
        |> put_req_header("accept", "application/json")
        |> dispatch()

      assert unauth.status == 401

      # Public registration (regular user + admin user)
      user_resp =
        build_conn(:post, "/api/users", %{
          "name" => "Regular User",
          "email" => "user@example.com",
          "password" => "Secret123*",
          "role" => "user"
        })
        |> put_req_header("accept", "application/json")
        |> dispatch()

      assert user_resp.status == 201

      admin_resp =
        build_conn(:post, "/api/users", %{
          "name" => "Admin User",
          "email" => "admin@example.com",
          "password" => "Secret123*",
          "role" => "admin"
        })
        |> put_req_header("accept", "application/json")
        |> dispatch()

      assert admin_resp.status == 201

      # Login as regular user -> 200 JWT
      user_login =
        build_conn(:post, "/api/users/login", %{
          "email" => "user@example.com",
          "password" => "Secret123*"
        })
        |> put_req_header("accept", "application/json")
        |> dispatch()

      assert user_login.status == 200
      user_token = Jason.decode!(user_login.resp_body)["data"]["token"]

      # Authenticated GET /api/users -> 200
      list_conn =
        build_conn(:get, "/api/users")
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{user_token}")
        |> dispatch()

      assert list_conn.status == 200
      assert length(Jason.decode!(list_conn.resp_body)["data"]) == 2

      # Non-admin DELETE /api/users/1 -> 403
      forbidden_del =
        build_conn(:delete, "/api/users/1")
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{user_token}")
        |> dispatch()

      assert forbidden_del.status == 403

      # Login as admin -> DELETE /api/users/1 -> 204
      admin_login =
        build_conn(:post, "/api/users/login", %{
          "email" => "admin@example.com",
          "password" => "Secret123*"
        })
        |> put_req_header("accept", "application/json")
        |> dispatch()

      admin_token = Jason.decode!(admin_login.resp_body)["data"]["token"]

      admin_del =
        build_conn(:delete, "/api/users/1")
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{admin_token}")
        |> dispatch()

      assert admin_del.status == 204
    end
  end
end
