defmodule EnfermedadesAppWeb.Live.AuthHookTest do
  use ExUnit.Case, async: false

  alias EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException
  alias EnfermedadesApp.Domain.Users.Models.User
  alias EnfermedadesApp.Infrastructure.Security.Guardian
  alias EnfermedadesAppWeb.Live.AuthHook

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
    def get_by_email(_), do: {:error, UserNotFoundException.exception([])}
    @impl true
    def list(_), do: {:ok, []}
    @impl true
    def update(u), do: {:ok, u}
    @impl true
    def delete(_), do: :ok
    @impl true
    def exists_by_email?(_), do: false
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

    prev_repo = Application.get_env(:enfermedades_app, :user_repository_adapter)
    prev_guardian = Application.get_env(:enfermedades_app, Guardian, [])
    Application.put_env(:enfermedades_app, :user_repository_adapter, InMemoryUserRepo)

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
      if prev_repo,
        do: Application.put_env(:enfermedades_app, :user_repository_adapter, prev_repo),
        else: Application.delete_env(:enfermedades_app, :user_repository_adapter)

      Application.put_env(:enfermedades_app, Guardian, prev_guardian)
    end)

    hash = "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890"

    {:ok, a} =
      User.create(%{
        name: "Admin",
        email: "admin@crud.com",
        password_hash: hash,
        role: :admin,
        status: :active
      })

    {:ok, s} =
      User.create(%{
        name: "Student",
        email: "student@crud.com",
        password_hash: hash,
        role: :estudiante,
        status: :active
      })

    {:ok, i} =
      User.create(%{
        name: "Inactive",
        email: "inactive@crud.com",
        password_hash: hash,
        role: :user,
        status: :inactive
      })

    {:ok, admin} = InMemoryUserRepo.create(a)
    {:ok, student} = InMemoryUserRepo.create(s)
    {:ok, inactive} = InMemoryUserRepo.create(i)
    {:ok, admin: admin, student: student, inactive: inactive}
  end

  test "resolves scope and enforces auth/admin lifecycle hooks", %{
    admin: admin,
    student: student,
    inactive: inactive
  } do
    {:ok, admin_token, _} = Guardian.encode_and_sign(admin)
    {:ok, student_token, _} = Guardian.encode_and_sign(student)
    {:ok, inactive_token, _} = Guardian.encode_and_sign(inactive)

    socket = %Phoenix.LiveView.Socket{
      private: %{live_temp: %{}},
      assigns: %{__changed__: %{}, flash: %{}}
    }

    assert {:halt, %{redirected: {:redirect, %{to: "/login"}}}} =
             AuthHook.on_mount(:require_authenticated_user, %{}, %{}, socket)

    assert {:halt, %{redirected: {:redirect, %{to: "/login"}}}} =
             AuthHook.on_mount(
               :require_authenticated_user,
               %{},
               %{"auth_token" => inactive_token},
               socket
             )

    assert {:cont, authed} =
             AuthHook.on_mount(
               :require_authenticated_user,
               %{},
               %{"auth_token" => admin_token},
               socket
             )

    assert authed.assigns.current_scope.current_user.email == "admin@crud.com"
    assert authed.assigns.current_scope.admin?

    assert {:cont, _} =
             AuthHook.on_mount(:require_admin_user, %{}, %{"auth_token" => admin_token}, socket)

    assert {:halt, %{redirected: {:redirect, %{to: "/"}}}} =
             AuthHook.on_mount(:require_admin_user, %{}, %{"auth_token" => student_token}, socket)

    assert {:halt, %{redirected: {:redirect, %{to: "/"}}}} =
             AuthHook.on_mount(
               :redirect_if_authenticated,
               %{},
               %{"auth_token" => admin_token},
               socket
             )
  end
end
