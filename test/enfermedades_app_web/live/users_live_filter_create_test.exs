defmodule EnfermedadesAppWeb.Live.UsersLiveFilterCreateTest do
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
      p = with({n, ""} when is_binary(id) <- Integer.parse(id), do: n, else: (_ -> id))

      Agent.get(
        __MODULE__,
        &(((u = Map.get(&1.users, p)) && {:ok, u}) ||
            {:error, UserNotFoundException.exception(id: id)})
      )
    end

    @impl true
    def get_by_email(email),
      do:
        Agent.get(
          __MODULE__,
          &(((u = Enum.find(Map.values(&1.users), fn x -> x.email == email end)) && {:ok, u}) ||
              {:error, UserNotFoundException.exception(email: email)})
        )

    @impl true
    def list(f),
      do:
        Agent.get(__MODULE__, fn s ->
          items = s.users |> Map.values() |> Enum.sort_by(& &1.id) |> filter(f)
          {:ok, items |> Enum.drop(Map.get(f, :offset, 0)) |> Enum.take(Map.get(f, :limit, 20))}
        end)

    @impl true
    def update(u), do: {:ok, u}
    @impl true
    def delete(_), do: :ok
    @impl true
    def exists_by_email?(email),
      do: Agent.get(__MODULE__, &Enum.any?(Map.values(&1.users), fn u -> u.email == email end))

    defp filter(users, f) do
      Enum.filter(users, fn u ->
        (is_nil(f[:role]) or to_string(u.role) == to_string(f[:role])) and
          (is_nil(f[:search]) or
             String.contains?(String.downcase(u.name), String.downcase(f[:search])))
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
      Enum.zip(
        [:user_repository_adapter, :user_read_query_adapter, :password_hasher_adapter],
        Tuple.to_list(prev)
      )
      |> Enum.each(fn {k, v} ->
        if v,
          do: Application.put_env(:enfermedades_app, k, v),
          else: Application.delete_env(:enfermedades_app, k)
      end)

      Application.put_env(:enfermedades_app, Guardian, elem(prev, 3))
    end)

    {:ok, a} =
      User.create(%{
        name: "Admin",
        email: "admin@crud.com",
        password_hash: FakeHasher.hash_password("Admin123*"),
        role: :admin
      })

    {:ok, s} =
      User.create(%{
        name: "Estudiante",
        email: "student@crud.com",
        password_hash: FakeHasher.hash_password("Student123*"),
        role: :estudiante
      })

    {:ok, saved_admin} = InMemoryUserRepo.create(a)
    {:ok, _} = InMemoryUserRepo.create(s)
    {:ok, token, _} = Guardian.encode_and_sign(saved_admin)
    {:ok, admin_conn: Plug.Test.init_test_session(build_conn(), %{"auth_token" => token})}
  end

  test "guards unauthenticated access, filters list, creates user, and looks up by email", %{
    admin_conn: conn
  } do
    assert {:error, {:redirect, %{to: "/login"}}} = live(build_conn(), "/users")

    {:ok, view, _} = live(conn, "/users")
    assert has_element?(view, "#users-1") and has_element?(view, "#users-2")

    view
    |> form("#users-filter-form", filters: %{"role" => "estudiante", "search" => "Estudiante"})
    |> render_change()

    refute has_element?(view, "#users-1")
    assert has_element?(view, "#users-2")

    view |> element("#users-reset-filters-btn") |> render_click()
    assert has_element?(view, "#users-1")

    view |> element("#new-user-button") |> render_click()

    view
    |> form("#user-form",
      user: %{"name" => "Ana", "email" => "admin@crud.com", "password" => "Secret123*"}
    )
    |> render_submit()

    assert has_element?(view, "#user-form-error")

    view
    |> form("#user-form",
      user: %{"name" => "Carlos Ruiz", "email" => "carlos@crud.com", "password" => "Secret123*"}
    )
    |> render_submit()

    assert has_element?(view, "#users-3")

    view
    |> form("#user-lookup-email-form", lookup: %{"email" => "carlos@crud.com"})
    |> render_submit()

    assert has_element?(view, "#user-detail-panel")
    view |> element("#close-user-detail-link") |> render_click()
    refute has_element?(view, "#user-detail-panel")
  end
end
