defmodule EnfermedadesAppWeb.Api.EnfermedadApiRouterTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Plug.Conn

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadNotFoundException
  alias EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException
  alias EnfermedadesApp.Infrastructure.Security.Guardian
  alias EnfermedadesAppWeb.{ApiSpec, Router}

  defmodule InMemoryUserRepo do
    @behaviour EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort

    def start_link(_opts), do: Agent.start_link(fn -> %{next_id: 1, users: %{}} end)
    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

    defp repo, do: Process.get(:enf_api_user_repo)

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
    def list(_filters) do
      Agent.get(repo(), fn state ->
        {:ok, state.users |> Map.values() |> Enum.sort_by(& &1.id)}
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

  defmodule InMemoryEnfermedadRepo do
    @behaviour EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort

    def start_link(_opts), do: Agent.start_link(fn -> %{next_id: 1, items: %{}} end)
    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

    defp repo, do: Process.get(:enf_api_enfermedad_repo)

    @impl true
    def create(enfermedad) do
      Agent.get_and_update(repo(), fn state ->
        id = enfermedad.id || state.next_id
        saved = %{enfermedad | id: id}

        {{:ok, saved},
         %{state | next_id: max(state.next_id, id + 1), items: Map.put(state.items, id, saved)}}
      end)
    end

    @impl true
    def get_by_id(id) do
      parsed = parse_id(id)

      Agent.get(repo(), fn state ->
        case Map.get(state.items, parsed) do
          nil -> {:error, EnfermedadNotFoundException.exception(id: id)}
          item -> {:ok, item}
        end
      end)
    end

    @impl true
    def get_by_nombre(nombre) do
      Agent.get(repo(), fn state ->
        case Enum.find(Map.values(state.items), &(&1.nombre == nombre)) do
          nil -> {:error, EnfermedadNotFoundException.exception(nombre: nombre)}
          item -> {:ok, item}
        end
      end)
    end

    @impl true
    def list(filters) do
      Agent.get(repo(), fn state ->
        items =
          state.items
          |> Map.values()
          |> Enum.sort_by(& &1.id)
          |> filter_by_contagiosa(Map.get(filters, :es_contagiosa))
          |> filter_search(Map.get(filters, :search))

        offset = Map.get(filters, :offset, 0)
        limit = Map.get(filters, :limit, 20)
        {:ok, items |> Enum.drop(offset) |> Enum.take(limit)}
      end)
    end

    @impl true
    def update(enfermedad) do
      Agent.get_and_update(repo(), fn state ->
        if Map.has_key?(state.items, enfermedad.id) do
          {{:ok, enfermedad}, %{state | items: Map.put(state.items, enfermedad.id, enfermedad)}}
        else
          {{:error, EnfermedadNotFoundException.exception(id: enfermedad.id)}, state}
        end
      end)
    end

    @impl true
    def delete(id) do
      parsed = parse_id(id)

      Agent.get_and_update(repo(), fn state ->
        if Map.has_key?(state.items, parsed) do
          {:ok, %{state | items: Map.delete(state.items, parsed)}}
        else
          {{:error, EnfermedadNotFoundException.exception(id: id)}, state}
        end
      end)
    end

    @impl true
    def exists_by_nombre?(nombre) do
      Agent.get(repo(), fn state ->
        Enum.any?(Map.values(state.items), &(&1.nombre == nombre))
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

    defp filter_by_contagiosa(items, nil), do: items
    defp filter_by_contagiosa(items, flag), do: Enum.filter(items, &(&1.es_contagiosa == flag))

    defp filter_search(items, nil), do: items

    defp filter_search(items, search) do
      term = String.downcase(search)

      Enum.filter(items, fn item ->
        String.contains?(String.downcase(item.nombre), term) or
          String.contains?(String.downcase(item.nombre_cientifico), term)
      end)
    end
  end

  defmodule FakeHasher do
    @behaviour EnfermedadesApp.Domain.Users.Ports.PasswordHasherPort
    @impl true
    def hash_password(raw), do: "hashed:" <> raw <> ":1234567890"
    @impl true
    def verify_password(raw, hash), do: hash_password(raw) == hash
  end

  setup do
    user_repo = start_supervised!(InMemoryUserRepo)
    enf_repo = start_supervised!(InMemoryEnfermedadRepo)
    Process.put(:enf_api_user_repo, user_repo)
    Process.put(:enf_api_enfermedad_repo, enf_repo)

    prev_user_repo = Application.get_env(:enfermedades_app, :user_repository_adapter)
    prev_user_read = Application.get_env(:enfermedades_app, :user_read_query_adapter)
    prev_enf_repo = Application.get_env(:enfermedades_app, :enfermedad_repository_adapter)
    prev_enf_read = Application.get_env(:enfermedades_app, :enfermedad_read_query_adapter)
    prev_disease_repo = Application.get_env(:enfermedades_app, :disease_repository_adapter)
    prev_hasher = Application.get_env(:enfermedades_app, :password_hasher_adapter)
    prev_guardian = Application.get_env(:enfermedades_app, Guardian, [])

    Application.put_env(:enfermedades_app, :user_repository_adapter, InMemoryUserRepo)
    Application.put_env(:enfermedades_app, :user_read_query_adapter, nil)
    Application.put_env(:enfermedades_app, :enfermedad_repository_adapter, InMemoryEnfermedadRepo)
    Application.put_env(:enfermedades_app, :enfermedad_read_query_adapter, nil)
    Application.put_env(:enfermedades_app, :disease_repository_adapter, InMemoryEnfermedadRepo)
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
      restore_env(:user_repository_adapter, prev_user_repo)
      restore_env(:user_read_query_adapter, prev_user_read)
      restore_env(:enfermedad_repository_adapter, prev_enf_repo)
      restore_env(:enfermedad_read_query_adapter, prev_enf_read)
      restore_env(:disease_repository_adapter, prev_disease_repo)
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

  describe "OpenApiSpec & CORS for Enfermedades" do
    test "exposes Enfermedades routes and schemas in /api/openapi and allows CORS preflight" do
      spec = ApiSpec.spec()
      assert Map.has_key?(spec.paths, "/api/enfermedades")
      assert Map.has_key?(spec.paths, "/api/enfermedades/{id}")
      assert Map.has_key?(spec.paths, "/api/enfermedades/nombre/{nombre}")

      schemas = spec.components.schemas
      assert Map.has_key?(schemas, "Enfermedad")
      assert Map.has_key?(schemas, "CreateEnfermedadRequest")
      assert Map.has_key?(schemas, "UpdateEnfermedadRequest")
      assert Map.has_key?(schemas, "EnfermedadResponse")
      assert Map.has_key?(schemas, "EnfermedadListResponse")
      assert Map.has_key?(schemas, "EnfermedadErrorResponse")

      conn =
        build_conn(:get, "/api/openapi")
        |> put_req_header("accept", "application/json")
        |> dispatch()

      assert conn.status == 200
      body = Jason.decode!(conn.resp_body)
      assert Map.has_key?(body["paths"], "/api/enfermedades")
      assert Map.has_key?(body["paths"], "/api/enfermedades/{id}")
      assert Map.has_key?(body["paths"], "/api/enfermedades/nombre/{nombre}")

      preflight =
        build_conn(:options, "/api/enfermedades")
        |> put_req_header("origin", "http://localhost:4000")
        |> put_req_header("access-control-request-method", "POST")
        |> dispatch()

      assert preflight.status == 204
      assert get_resp_header(preflight, "access-control-allow-origin") == ["*"]
    end
  end

  describe "Routed Enfermedades API with Guardian JWT & RBAC" do
    test "enforces authentication and admin role across routed CRUDL endpoints" do
      # Unauthenticated requests -> 401
      unauth_list =
        build_conn(:get, "/api/enfermedades")
        |> put_req_header("accept", "application/json")
        |> dispatch()

      assert unauth_list.status == 401

      unauth_create =
        build_conn(:post, "/api/enfermedades", %{"nombre" => "Gripe"})
        |> put_req_header("accept", "application/json")
        |> dispatch()

      assert unauth_create.status == 401

      # Register regular user & admin user
      assert build_conn(:post, "/api/users", %{
               "name" => "Estudiante Demo",
               "email" => "student@example.com",
               "password" => "Secret123*",
               "role" => "estudiante"
             })
             |> put_req_header("accept", "application/json")
             |> dispatch()
             |> Map.fetch!(:status) == 201

      assert build_conn(:post, "/api/users", %{
               "name" => "Admin Demo",
               "email" => "admin@example.com",
               "password" => "Secret123*",
               "role" => "admin"
             })
             |> put_req_header("accept", "application/json")
             |> dispatch()
             |> Map.fetch!(:status) == 201

      student_token = login_and_get_token("student@example.com", "Secret123*")
      admin_token = login_and_get_token("admin@example.com", "Secret123*")

      # Non-admin write operations -> 403 Forbidden
      forbidden_create =
        build_conn(:post, "/api/enfermedades", %{
          "nombre" => "Gripe comun",
          "nombre_cientifico" => "Influenza",
          "nivel_gravedad" => "Leve",
          "sintomas" => "Fiebre, tos",
          "medicamentos" => "Paracetamol"
        })
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{student_token}")
        |> dispatch()

      assert forbidden_create.status == 403

      # Admin POST /api/enfermedades -> 201 Created
      create_conn =
        build_conn(:post, "/api/enfermedades", %{
          "nombre" => "Gripe comun",
          "nombre_cientifico" => "Influenza",
          "nivel_gravedad" => "Leve",
          "sintomas" => ["Fiebre", "Tos"],
          "medicamentos" => "Paracetamol, Loratadina",
          "es_contagiosa" => true,
          "es_cubierta_por_pos" => true,
          "requiere_incapacidad" => false
        })
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{admin_token}")
        |> dispatch()

      assert create_conn.status == 201
      created = Jason.decode!(create_conn.resp_body)["data"]
      assert created["id"] == 1
      assert created["nombre"] == "Gripe comun"
      assert created["nivel_gravedad_label"] == "Leve"

      # Duplicate nombre as admin -> 409 Conflict
      dup_conn =
        build_conn(:post, "/api/enfermedades", %{
          "nombre" => "Gripe comun",
          "nombre_cientifico" => "Influenza B",
          "nivel_gravedad" => "Leve",
          "sintomas" => "Fiebre",
          "medicamentos" => "Paracetamol"
        })
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{admin_token}")
        |> dispatch()

      assert dup_conn.status == 409

      # Student/authenticated GET endpoints -> 200 OK
      list_conn =
        build_conn(:get, "/api/enfermedades?es_contagiosa=true&search=Gripe")
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{student_token}")
        |> dispatch()

      assert list_conn.status == 200
      list_body = Jason.decode!(list_conn.resp_body)
      assert length(list_body["data"]) == 1
      assert list_body["meta"]["total"] == 1

      show_conn =
        build_conn(:get, "/api/enfermedades/1")
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{student_token}")
        |> dispatch()

      assert show_conn.status == 200
      assert Jason.decode!(show_conn.resp_body)["data"]["nombre"] == "Gripe comun"

      by_nombre_conn =
        build_conn(:get, "/api/enfermedades/nombre/Gripe%20comun")
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{student_token}")
        |> dispatch()

      assert by_nombre_conn.status == 200
      assert Jason.decode!(by_nombre_conn.resp_body)["data"]["id"] == 1

      # Non-admin update & delete -> 403 Forbidden
      assert build_conn(:put, "/api/enfermedades/1", %{"nivel_gravedad" => "Grave"})
             |> put_req_header("accept", "application/json")
             |> put_req_header("authorization", "Bearer #{student_token}")
             |> dispatch()
             |> Map.fetch!(:status) == 403

      assert build_conn(:delete, "/api/enfermedades/1")
             |> put_req_header("accept", "application/json")
             |> put_req_header("authorization", "Bearer #{student_token}")
             |> dispatch()
             |> Map.fetch!(:status) == 403

      # Admin PUT & PATCH -> 200 OK
      put_conn =
        build_conn(:put, "/api/enfermedades/1", %{
          "nivel_gravedad" => "Moderada",
          "requiere_incapacidad" => true
        })
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{admin_token}")
        |> dispatch()

      assert put_conn.status == 200
      assert Jason.decode!(put_conn.resp_body)["data"]["nivel_gravedad_label"] == "Moderada"

      patch_conn =
        build_conn(:patch, "/api/enfermedades/1", %{"nivel_gravedad" => "Grave"})
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{admin_token}")
        |> dispatch()

      assert patch_conn.status == 200
      assert Jason.decode!(patch_conn.resp_body)["data"]["nivel_gravedad_label"] == "Grave"

      # Admin DELETE -> 204 No Content and subsequent GET -> 404
      del_conn =
        build_conn(:delete, "/api/enfermedades/1")
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{admin_token}")
        |> dispatch()

      assert del_conn.status == 204
      assert del_conn.resp_body == ""

      after_del =
        build_conn(:get, "/api/enfermedades/1")
        |> put_req_header("accept", "application/json")
        |> put_req_header("authorization", "Bearer #{student_token}")
        |> dispatch()

      assert after_del.status == 404
    end
  end

  defp login_and_get_token(email, password) do
    conn =
      build_conn(:post, "/api/users/login", %{"email" => email, "password" => password})
      |> put_req_header("accept", "application/json")
      |> dispatch()

    assert conn.status == 200
    Jason.decode!(conn.resp_body)["data"]["token"]
  end
end
