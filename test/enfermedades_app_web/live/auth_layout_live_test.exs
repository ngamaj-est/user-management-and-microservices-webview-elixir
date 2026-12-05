defmodule EnfermedadesAppWeb.Live.AuthLayoutLiveTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest
  import Plug.Conn

  alias EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException
  alias EnfermedadesApp.Domain.Users.Models.User
  alias EnfermedadesApp.Infrastructure.Security.Guardian
  alias EnfermedadesAppWeb.Live.AuthHook

  @endpoint EnfermedadesAppWeb.Endpoint

  defmodule InMemoryUserRepo do
    @behaviour EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort

    def start_link(_opts),
      do: Agent.start_link(fn -> %{next_id: 1, users: %{}} end, name: __MODULE__)

    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

    def reset! do
      Agent.update(__MODULE__, fn _state -> %{next_id: 1, users: %{}} end)
    end

    @impl true
    def create(user) do
      Agent.get_and_update(__MODULE__, fn state ->
        id = user.id || state.next_id
        saved = %{user | id: id}

        {{:ok, saved},
         %{state | next_id: max(state.next_id, id + 1), users: Map.put(state.users, id, saved)}}
      end)
    end

    @impl true
    def get_by_id(id) do
      parsed = parse_id(id)

      Agent.get(__MODULE__, fn state ->
        case Map.get(state.users, parsed) do
          nil -> {:error, UserNotFoundException.exception(id: id)}
          user -> {:ok, user}
        end
      end)
    end

    @impl true
    def get_by_email(email) do
      Agent.get(__MODULE__, fn state ->
        case Enum.find(Map.values(state.users), &(&1.email == email)) do
          nil -> {:error, UserNotFoundException.exception(email: email)}
          user -> {:ok, user}
        end
      end)
    end

    @impl true
    def list(_filters), do: Agent.get(__MODULE__, fn state -> {:ok, Map.values(state.users)} end)

    @impl true
    def update(user) do
      Agent.get_and_update(__MODULE__, fn state ->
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

      Agent.get_and_update(__MODULE__, fn state ->
        {:ok, %{state | users: Map.delete(state.users, parsed)}}
      end)
    end

    @impl true
    def exists_by_email?(email) do
      Agent.get(__MODULE__, fn state ->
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
    {:ok, _} = Application.ensure_all_started(:phoenix_pubsub)
    {:ok, _} = Application.ensure_all_started(:phoenix_live_view)

    if is_nil(Process.whereis(EnfermedadesApp.PubSub)) do
      start_supervised!({Phoenix.PubSub, name: EnfermedadesApp.PubSub})
    end

    if is_nil(Process.whereis(EnfermedadesAppWeb.Endpoint)) do
      start_supervised!(EnfermedadesAppWeb.Endpoint)
    end

    start_supervised!(InMemoryUserRepo)
    InMemoryUserRepo.reset!()

    prev_repo = Application.get_env(:enfermedades_app, :user_repository_adapter)
    prev_hasher = Application.get_env(:enfermedades_app, :password_hasher_adapter)
    prev_guardian = Application.get_env(:enfermedades_app, Guardian, [])

    Application.put_env(:enfermedades_app, :user_repository_adapter, InMemoryUserRepo)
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

    {:ok, admin} =
      User.create(%{
        name: "Admin Clinico",
        email: "admin@crud.com",
        password_hash: FakeHasher.hash_password("Admin123*"),
        role: :admin,
        status: :active
      })

    {:ok, saved_admin} = InMemoryUserRepo.create(admin)

    {:ok, student} =
      User.create(%{
        name: "Estudiante Uno",
        email: "student@crud.com",
        password_hash: FakeHasher.hash_password("Student123*"),
        role: :estudiante,
        status: :active
      })

    {:ok, saved_student} = InMemoryUserRepo.create(student)

    {:ok, inactive} =
      User.create(%{
        name: "Usuario Inactivo",
        email: "inactive@crud.com",
        password_hash: FakeHasher.hash_password("Inactive123*"),
        role: :user,
        status: :inactive
      })

    {:ok, saved_inactive} = InMemoryUserRepo.create(inactive)

    on_exit(fn ->
      restore_env(:user_repository_adapter, prev_repo)
      restore_env(:password_hasher_adapter, prev_hasher)
      Application.put_env(:enfermedades_app, Guardian, prev_guardian)
    end)

    {:ok, admin: saved_admin, student: saved_student, inactive: saved_inactive}
  end

  defp restore_env(key, nil), do: Application.delete_env(:enfermedades_app, key)
  defp restore_env(key, value), do: Application.put_env(:enfermedades_app, key, value)

  describe "AuthHook" do
    test "resolves scope and enforces auth/admin lifecycle hooks", %{
      admin: admin,
      student: student,
      inactive: inactive
    } do
      {:ok, admin_token, _} = Guardian.encode_and_sign(admin)
      {:ok, student_token, _} = Guardian.encode_and_sign(student)
      {:ok, inactive_token, _} = Guardian.encode_and_sign(inactive)

      base_socket = %Phoenix.LiveView.Socket{
        private: %{live_temp: %{}},
        assigns: %{__changed__: %{}, flash: %{}}
      }

      # Unauthenticated user halted on protected route
      assert {:halt, %Phoenix.LiveView.Socket{redirected: {:redirect, %{to: "/login"}}}} =
               AuthHook.on_mount(:require_authenticated_user, %{}, %{}, base_socket)

      # Inactive user treated as unauthenticated
      assert {:halt, %Phoenix.LiveView.Socket{redirected: {:redirect, %{to: "/login"}}}} =
               AuthHook.on_mount(
                 :require_authenticated_user,
                 %{},
                 %{"auth_token" => inactive_token},
                 base_socket
               )

      # Valid admin token passes :require_authenticated_user and :require_admin_user
      assert {:cont, authed_socket} =
               AuthHook.on_mount(
                 :require_authenticated_user,
                 %{},
                 %{"auth_token" => admin_token},
                 base_socket
               )

      assert authed_socket.assigns.current_scope.current_user.email == "admin@crud.com"
      assert authed_socket.assigns.current_scope.admin? == true

      assert {:cont, _} =
               AuthHook.on_mount(
                 :require_admin_user,
                 %{},
                 %{"auth_token" => admin_token},
                 base_socket
               )

      # Non-admin user halted on :require_admin_user
      assert {:halt, %Phoenix.LiveView.Socket{redirected: {:redirect, %{to: "/"}}}} =
               AuthHook.on_mount(
                 :require_admin_user,
                 %{},
                 %{"auth_token" => student_token},
                 base_socket
               )

      # Signed-in user redirected away from /login
      assert {:halt, %Phoenix.LiveView.Socket{redirected: {:redirect, %{to: "/"}}}} =
               AuthHook.on_mount(
                 :redirect_if_authenticated,
                 %{},
                 %{"auth_token" => admin_token},
                 base_socket
               )
    end
  end

  describe "SessionController & LoginLive" do
    test "unauthenticated dashboard redirects to /login and login flow signs user in and out" do
      # Unauthenticated GET / redirects to /login
      unauth_conn = get(build_conn(), "/")

      assert unauth_conn.status == 302
      assert get_resp_header(unauth_conn, "location") == ["/login"]

      # Mount /login LiveView
      {:ok, login_view, _html} = live(build_conn(), "/login")
      assert has_element?(login_view, "#login-page")
      assert has_element?(login_view, "#login-form")
      assert has_element?(login_view, "#nav-login-link")
      refute has_element?(login_view, "#logout-button")

      # Invalid credentials render #login-error and keep user on /login
      login_view
      |> form("#login-form",
        login: %{"email" => "admin@crud.com", "password" => "WrongPassword"}
      )
      |> render_submit()

      assert has_element?(login_view, "#login-error")

      # Valid credentials trigger POST /session via phx-trigger-action
      login_view
      |> form("#login-form",
        login: %{"email" => "admin@crud.com", "password" => "Admin123*"}
      )
      |> render_submit()

      refute has_element?(login_view, "#login-error")

      authed_conn =
        login_view
        |> form("#login-form",
          login: %{"email" => "admin@crud.com", "password" => "Admin123*"}
        )
        |> follow_trigger_action(build_conn())

      assert authed_conn.status == 302
      assert get_resp_header(authed_conn, "location") == ["/"]
      assert is_binary(get_session(authed_conn, :auth_token))

      # Authenticated DashboardLive & navigation shell
      {:ok, dash_view, _html} = live(authed_conn, "/")
      assert has_element?(dash_view, "#main-nav")
      assert has_element?(dash_view, "#nav-user-badge")
      assert has_element?(dash_view, "#logout-button")
      assert has_element?(dash_view, "#dashboard-shell")
      assert has_element?(dash_view, "#dashboard-card-enfermedades")
      assert has_element?(dash_view, "#dashboard-card-users")

      # Navigate to /enfermedades and /users shell sections
      {:ok, enf_view, _html} =
        dash_view
        |> element("#nav-enfermedades-link")
        |> render_click()
        |> follow_redirect(authed_conn)

      assert has_element?(enf_view, "#section-enfermedades-placeholder")

      {:ok, users_view, _html} =
        enf_view
        |> element("#nav-users-link")
        |> render_click()
        |> follow_redirect(authed_conn)

      assert has_element?(users_view, "#section-users-placeholder")

      # DELETE /session clears session and redirects to /login
      logout_conn =
        authed_conn
        |> delete("/session")

      assert logout_conn.status == 302
      assert get_resp_header(logout_conn, "location") == ["/login"]
    end
  end
end
