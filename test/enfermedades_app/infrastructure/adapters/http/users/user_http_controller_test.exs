defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.UserHttpControllerTest do
  use ExUnit.Case, async: true

  import Phoenix.ConnTest
  import Plug.Conn

  alias EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException
  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.Controllers.UserController
  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.Mappers.UserHttpMapper

  defmodule InMemoryRepo do
    @behaviour EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort

    def start_link(_opts), do: Agent.start_link(fn -> %{next_id: 1, users: %{}} end)
    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

    defp repo, do: Process.get(:http_test_repo)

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
          |> filter_search(Map.get(filters, :search))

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

    defp filter_search(users, nil), do: users

    defp filter_search(users, search) do
      term = String.downcase(search)

      Enum.filter(
        users,
        &(String.contains?(String.downcase(&1.name), term) or String.contains?(&1.email, term))
      )
    end
  end

  defmodule FakeHasher do
    @behaviour EnfermedadesApp.Domain.Users.Ports.PasswordHasherPort
    @impl true
    def hash_password(raw), do: "hashed:" <> raw <> ":1234567890"
    @impl true
    def verify_password(raw, hash), do: hash_password(raw) == hash
  end

  defmodule FakeTokenProvider do
    @behaviour EnfermedadesApp.Domain.Users.Ports.TokenProviderPort
    @impl true
    def generate_token(user), do: {:ok, "jwt-#{user.id}"}
    @impl true
    def verify_token("jwt-" <> id), do: {:ok, %{"sub" => id}}
    def verify_token(_), do: {:error, :invalid}
  end

  setup do
    repo = start_supervised!(InMemoryRepo)
    Process.put(:http_test_repo, repo)

    deps = [
      user_repository: InMemoryRepo,
      password_hasher: FakeHasher,
      token_provider: FakeTokenProvider,
      read_query: nil
    ]

    conn =
      build_conn()
      |> put_req_header("accept", "application/json")
      |> assign(:user_deps, deps)

    {:ok, conn: conn}
  end

  describe "UserHttpMapper" do
    test "extracts nested or flat body params and maps error responses" do
      assert UserHttpMapper.extract_body_params(%{"user" => %{"name" => "Ana"}}) == %{
               "name" => "Ana"
             }

      assert UserHttpMapper.extract_body_params(%{"id" => "1", "name" => "Ana"}) == %{
               "name" => "Ana"
             }

      {status, err_dto} = UserHttpMapper.to_error_response(UserNotFoundException.exception(id: 9))
      assert status == 404
      assert err_dto.error.code == :user_not_found
    end
  end

  describe "UserController CRUDL, lifecycle, and auth" do
    test "creates, lists, shows, updates, activates/deactivates, changes password, logs in, and deletes",
         %{conn: conn} do
      # Create (201)
      create_conn =
        UserController.create(conn, %{
          "name" => "Ana Perez",
          "email" => "ANA@example.com",
          "password" => "Secret123*"
        })

      assert create_conn.status == 201
      created_body = Jason.decode!(create_conn.resp_body)
      assert created_body["data"]["id"] == 1
      assert created_body["data"]["email"] == "ana@example.com"
      refute Map.has_key?(created_body["data"], "password_hash")

      # Duplicate email -> 409 Conflict
      dup_conn =
        UserController.create(conn, %{
          "name" => "Otra Ana",
          "email" => "ana@example.com",
          "password" => "Secret123*"
        })

      assert dup_conn.status == 409
      assert Jason.decode!(dup_conn.resp_body)["error"]["code"] == "user_already_exists"

      # List (200)
      list_conn = UserController.index(conn, %{"page" => "1", "per_page" => "10"})
      assert list_conn.status == 200
      list_body = Jason.decode!(list_conn.resp_body)
      assert length(list_body["data"]) == 1
      assert list_body["meta"]["total"] == 1

      # Show (200 and 404)
      show_conn = UserController.show(conn, %{"id" => "1"})
      assert show_conn.status == 200
      assert Jason.decode!(show_conn.resp_body)["data"]["name"] == "Ana Perez"

      not_found_conn = UserController.show(conn, %{"id" => "999"})
      assert not_found_conn.status == 404

      # Update (200)
      update_conn =
        UserController.update(conn, %{"id" => "1", "name" => "Ana Maria", "role" => "admin"})

      assert update_conn.status == 200
      updated_body = Jason.decode!(update_conn.resp_body)
      assert updated_body["data"]["name"] == "Ana Maria"
      assert updated_body["data"]["role"] == "admin"

      # Deactivate -> login returns 403 -> Activate -> login returns 200
      deact_conn = UserController.deactivate(conn, %{"id" => "1"})
      assert deact_conn.status == 200
      assert Jason.decode!(deact_conn.resp_body)["data"]["status"] == "inactive"

      inactive_login_conn =
        UserController.login(conn, %{"email" => "ana@example.com", "password" => "Secret123*"})

      assert inactive_login_conn.status == 403

      act_conn = UserController.activate(conn, %{"id" => "1"})
      assert act_conn.status == 200
      assert Jason.decode!(act_conn.resp_body)["data"]["status"] == "active"

      # Change password -> login with new password
      cp_conn =
        UserController.change_password(conn, %{
          "id" => "1",
          "current_password" => "Secret123*",
          "new_password" => "NewSecret123*"
        })

      assert cp_conn.status == 200

      login_conn =
        UserController.login(conn, %{"email" => "ana@example.com", "password" => "NewSecret123*"})

      assert login_conn.status == 200
      login_body = Jason.decode!(login_conn.resp_body)
      assert login_body["data"]["token"] == "jwt-1"
      assert login_body["data"]["token_type"] == "Bearer"

      # Delete (204)
      del_conn = UserController.delete(conn, %{"id" => "1"})
      assert del_conn.status == 204
      assert del_conn.resp_body == ""
    end
  end
end
