defmodule EnfermedadesAppWeb.Live.UsersLiveEditLifecycleTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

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
    def create(u),
      do:
        Agent.get_and_update(__MODULE__, fn s ->
          id = u.id || s.next_id
          saved = %{u | id: id}

          {{:ok, saved},
           %{s | next_id: max(s.next_id, id + 1), users: Map.put(s.users, id, saved)}}
        end)

    @impl true
    def get_by_id(id) do
      p = with({n, ""} <- Integer.parse("#{id}"), do: n, else: (_ -> id))

      Agent.get(
        __MODULE__,
        &(((u = Map.get(&1.users, p)) && {:ok, u}) ||
            {:error, UserNotFoundException.exception(id: id)})
      )
    end

    @impl true
    def get_by_email(_), do: {:error, UserNotFoundException.exception([])}
    @impl true
    def list(_),
      do:
        Agent.get(__MODULE__, &{:ok, &1.users |> Map.values() |> Enum.sort_by(fn u -> u.id end)})

    @impl true
    def update(u),
      do:
        Agent.get_and_update(
          __MODULE__,
          &if(Map.has_key?(&1.users, u.id),
            do: {{:ok, u}, %{&1 | users: Map.put(&1.users, u.id, u)}},
            else: {{:error, UserNotFoundException.exception(id: u.id)}, &1}
          )
        )

    @impl true
    def delete(id) do
      p = with({n, ""} <- Integer.parse("#{id}"), do: n, else: (_ -> id))

      Agent.get_and_update(
        __MODULE__,
        &if(Map.has_key?(&1.users, p),
          do: {:ok, %{&1 | users: Map.delete(&1.users, p)}},
          else: {{:error, UserNotFoundException.exception(id: id)}, &1}
        )
      )
    end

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

  setup do
    {:ok, _} = Application.ensure_all_started(:phoenix_pubsub)
    {:ok, _} = Application.ensure_all_started(:phoenix_live_view)

    if is_nil(Process.whereis(EnfermedadesApp.PubSub)),
      do: start_supervised!({Phoenix.PubSub, name: EnfermedadesApp.PubSub})

    if is_nil(Process.whereis(EnfermedadesAppWeb.Endpoint)),
      do: start_supervised!(EnfermedadesAppWeb.Endpoint)

    start_supervised!(InMemoryUserRepo)
    InMemoryUserRepo.reset!()

    prev =
      {Application.get_env(:enfermedades_app, :user_repository_adapter),
       Application.get_env(:enfermedades_app, :user_read_query_adapter),
       Application.get_env(:enfermedades_app, :password_hasher_adapter),
       Application.get_env(:enfermedades_app, Guardian, [])}

    Application.put_env(:enfermedades_app, :user_repository_adapter, InMemoryUserRepo)
    Application.put_env(:enfermedades_app, :user_read_query_adapter, nil)
    Application.put_env(:enfermedades_app, :password_hasher_adapter, FakeHasher)

    unless Keyword.has_key?(elem(prev, 3), :secret_key) do
      Application.put_env(
        :enfermedades_app,
        Guardian,
        Keyword.put(
          elem(prev, 3),
          :secret_key,
          "test_secret_key_for_guardian_must_be_long_enough_2026_1234567890"
        )
      )
    end

    on_exit(fn ->
      if elem(prev, 0),
        do: Application.put_env(:enfermedades_app, :user_repository_adapter, elem(prev, 0)),
        else: Application.delete_env(:enfermedades_app, :user_repository_adapter)

      if elem(prev, 1),
        do: Application.put_env(:enfermedades_app, :user_read_query_adapter, elem(prev, 1)),
        else: Application.delete_env(:enfermedades_app, :user_read_query_adapter)

      if elem(prev, 2),
        do: Application.put_env(:enfermedades_app, :password_hasher_adapter, elem(prev, 2)),
        else: Application.delete_env(:enfermedades_app, :password_hasher_adapter)

      Application.put_env(:enfermedades_app, Guardian, elem(prev, 3))
    end)

    {:ok, a} =
      User.create(%{
        name: "Admin Principal",
        email: "admin@crud.com",
        password_hash: FakeHasher.hash_password("Admin123*"),
        role: :admin,
        status: :active
      })

    {:ok, c} =
      User.create(%{
        name: "Carlos Ruiz",
        email: "carlos@crud.com",
        password_hash: FakeHasher.hash_password("Secret123*"),
        role: :user,
        status: :active
      })

    {:ok, saved_admin} = InMemoryUserRepo.create(a)
    {:ok, _} = InMemoryUserRepo.create(c)
    {:ok, token, _} = Guardian.encode_and_sign(saved_admin)
    {:ok, admin_conn: Plug.Test.init_test_session(build_conn(), %{"auth_token" => token})}
  end

  test "updates user, changes password, toggles activation, and deletes user", %{admin_conn: conn} do
    {:ok, view, _} = live(conn, "/users")
    assert has_element?(view, "#users-2")

    view |> element("#edit-user-2") |> render_click()

    view
    |> form("#user-form",
      user: %{
        "name" => "Carlos Actualizado",
        "email" => "carlos@crud.com",
        "role" => "admin",
        "status" => "active"
      }
    )
    |> render_submit()

    assert render(element(view, "#users-2")) =~ "Carlos Actualizado"

    view |> element("#password-user-2") |> render_click()

    view
    |> form("#password-form",
      password: %{"current_password" => "Secret123*", "new_password" => "NewSecret123*"}
    )
    |> render_submit()

    refute has_element?(view, "#user-password-panel")

    view |> element("#deactivate-user-2") |> render_click()
    assert has_element?(view, "#activate-user-2")
    view |> element("#activate-user-2") |> render_click()
    assert has_element?(view, "#deactivate-user-2")

    view |> element("#delete-user-2") |> render_click()
    refute has_element?(view, "#users-2")
  end
end
