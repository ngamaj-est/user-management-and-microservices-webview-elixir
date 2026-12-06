defmodule EnfermedadesAppWeb.Live.LoginSessionLiveTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest
  import Plug.Conn

  alias EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException
  alias EnfermedadesApp.Domain.Users.Models.User
  alias EnfermedadesApp.Infrastructure.Security.Guardian

  @endpoint EnfermedadesAppWeb.Endpoint

  defmodule InMemoryUserRepo do
    @behaviour EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort

    def start_link(_), do: Agent.start_link(fn -> %{next_id: 1, users: %{}} end, name: __MODULE__)
    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}
    def reset!, do: Agent.update(__MODULE__, fn _ -> %{next_id: 1, users: %{}} end)

    @impl true
    def create(user) do
      Agent.get_and_update(__MODULE__, fn s ->
        id = user.id || s.next_id
        saved = %{user | id: id}
        {{:ok, saved}, %{s | next_id: max(s.next_id, id + 1), users: Map.put(s.users, id, saved)}}
      end)
    end

    @impl true
    def get_by_id(id) do
      parsed = with({n, ""} when is_binary(id) <- Integer.parse(id), do: n, else: (_ -> id))

      Agent.get(__MODULE__, fn s ->
        case Map.get(s.users, parsed) do
          nil -> {:error, UserNotFoundException.exception(id: id)}
          user -> {:ok, user}
        end
      end)
    end

    @impl true
    def get_by_email(email) do
      Agent.get(__MODULE__, fn s ->
        case Enum.find(Map.values(s.users), &(&1.email == email)) do
          nil -> {:error, UserNotFoundException.exception(email: email)}
          user -> {:ok, user}
        end
      end)
    end

    @impl true
    def list(_), do: Agent.get(__MODULE__, fn s -> {:ok, Map.values(s.users)} end)
    @impl true
    def update(u), do: {:ok, u}
    @impl true
    def delete(_), do: :ok
    @impl true
    def exists_by_email?(_), do: false
  end

  defmodule FakeHasher do
    @behaviour EnfermedadesApp.Domain.Users.Ports.PasswordHasherPort
    @impl true
    def hash_password(raw), do: "hashed:" <> raw <> ":1234567890"
    @impl true
    def verify_password(raw, hash), do: hash_password(raw) == hash
  end

  defmodule EmptyEnfermedadRepo do
    def list(_), do: {:ok, []}
  end

  setup do
    {:ok, _} = Application.ensure_all_started(:phoenix_pubsub)
    {:ok, _} = Application.ensure_all_started(:phoenix_live_view)

    if is_nil(Process.whereis(EnfermedadesApp.PubSub)),
      do: start_supervised!({Phoenix.PubSub, name: EnfermedadesApp.PubSub})

    if is_nil(Process.whereis(EnfermedadesAppWeb.Endpoint)),
      do: start_supervised!(EnfermedadesAppWeb.Endpoint)

    start_supervised!(InMemoryUserRepo)
    InMemoryUserRepo.reset!()

    prev = {
      Application.get_env(:enfermedades_app, :user_repository_adapter),
      Application.get_env(:enfermedades_app, :user_read_query_adapter),
      Application.get_env(:enfermedades_app, :enfermedad_repository_adapter),
      Application.get_env(:enfermedades_app, :enfermedad_read_query_adapter),
      Application.get_env(:enfermedades_app, :password_hasher_adapter),
      Application.get_env(:enfermedades_app, Guardian, [])
    }

    Application.put_env(:enfermedades_app, :user_repository_adapter, InMemoryUserRepo)
    Application.put_env(:enfermedades_app, :user_read_query_adapter, nil)
    Application.put_env(:enfermedades_app, :enfermedad_repository_adapter, EmptyEnfermedadRepo)
    Application.put_env(:enfermedades_app, :enfermedad_read_query_adapter, nil)
    Application.put_env(:enfermedades_app, :password_hasher_adapter, FakeHasher)

    unless Keyword.has_key?(elem(prev, 5), :secret_key) do
      Application.put_env(
        :enfermedades_app,
        Guardian,
        Keyword.put(
          elem(prev, 5),
          :secret_key,
          "test_secret_key_for_guardian_must_be_long_enough_2026_1234567890"
        )
      )
    end

    on_exit(fn ->
      restore(:user_repository_adapter, elem(prev, 0))
      restore(:user_read_query_adapter, elem(prev, 1))
      restore(:enfermedad_repository_adapter, elem(prev, 2))
      restore(:enfermedad_read_query_adapter, elem(prev, 3))
      restore(:password_hasher_adapter, elem(prev, 4))
      Application.put_env(:enfermedades_app, Guardian, elem(prev, 5))
    end)

    {:ok, admin} =
      User.create(%{
        name: "Admin Clinico",
        email: "admin@crud.com",
        password_hash: FakeHasher.hash_password("Admin123*"),
        role: :admin,
        status: :active
      })

    {:ok, _} = InMemoryUserRepo.create(admin)
    :ok
  end

  defp restore(k, nil), do: Application.delete_env(:enfermedades_app, k)
  defp restore(k, v), do: Application.put_env(:enfermedades_app, k, v)

  test "redirects unauthenticated dashboard, logs user in, navigates shell, and logs out" do
    unauth = get(build_conn(), "/")
    assert unauth.status == 302
    assert get_resp_header(unauth, "location") == ["/login"]

    {:ok, login_view, _} = live(build_conn(), "/login")
    assert has_element?(login_view, "#login-form")
    assert has_element?(login_view, "#login-submit-btn", "Login")
    refute has_element?(login_view, "#main-nav")

    login_view
    |> form("#login-form", login: %{"email" => "admin@crud.com", "password" => "Bad"})
    |> render_submit()

    assert has_element?(login_view, "#login-error")

    login_view
    |> form("#login-form", login: %{"email" => "admin@crud.com", "password" => "Admin123*"})
    |> render_submit()

    refute has_element?(login_view, "#login-error")

    authed_conn =
      login_view
      |> form("#login-form", login: %{"email" => "admin@crud.com", "password" => "Admin123*"})
      |> follow_trigger_action(build_conn())

    assert get_resp_header(authed_conn, "location") == ["/"]

    {:ok, dash_view, _} = live(authed_conn, "/")
    assert has_element?(dash_view, "#main-nav")
    refute has_element?(dash_view, "#nav-swagger-link")
    refute has_element?(dash_view, "#dashboard-card-api")
    assert has_element?(dash_view, "#nav-user-badge")
    assert has_element?(dash_view, "#dashboard-shell")

    {:ok, enf_view, _} =
      dash_view
      |> element("#nav-enfermedades-link")
      |> render_click()
      |> follow_redirect(authed_conn)

    assert has_element?(enf_view, "#enfermedades-live-page")

    {:ok, users_view, _} =
      enf_view |> element("#nav-users-link") |> render_click() |> follow_redirect(authed_conn)

    assert has_element?(users_view, "#users-live-page")

    logout_conn = delete(authed_conn, "/session")
    assert get_resp_header(logout_conn, "location") == ["/login"]
  end
end
