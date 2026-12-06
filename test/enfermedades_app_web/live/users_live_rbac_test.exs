defmodule EnfermedadesAppWeb.Live.UsersLiveRbacTest do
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
    def get_by_email(_), do: {:error, UserNotFoundException.exception([])}
    @impl true
    def list(_),
      do:
        Agent.get(__MODULE__, &{:ok, &1.users |> Map.values() |> Enum.sort_by(fn u -> u.id end)})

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

    prev =
      {Application.get_env(:enfermedades_app, :user_repository_adapter),
       Application.get_env(:enfermedades_app, :user_read_query_adapter),
       Application.get_env(:enfermedades_app, Guardian, [])}

    Application.put_env(:enfermedades_app, :user_repository_adapter, InMemoryUserRepo)
    Application.put_env(:enfermedades_app, :user_read_query_adapter, nil)

    unless Keyword.has_key?(elem(prev, 2), :secret_key) do
      Application.put_env(
        :enfermedades_app,
        Guardian,
        Keyword.put(
          elem(prev, 2),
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

      Application.put_env(:enfermedades_app, Guardian, elem(prev, 2))
    end)

    hash = "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890"

    {:ok, a} =
      User.create(%{
        name: "Admin Principal",
        email: "admin@crud.com",
        password_hash: hash,
        role: :admin,
        status: :active
      })

    {:ok, s} =
      User.create(%{
        name: "Estudiante Demo",
        email: "student@crud.com",
        password_hash: hash,
        role: :estudiante,
        status: :active
      })

    {:ok, saved_admin} = InMemoryUserRepo.create(a)
    {:ok, saved_student} = InMemoryUserRepo.create(s)
    {:ok, admin_token, _} = Guardian.encode_and_sign(saved_admin)
    {:ok, student_token, _} = Guardian.encode_and_sign(saved_student)

    {:ok,
     admin_conn: Plug.Test.init_test_session(build_conn(), %{"auth_token" => admin_token}),
     student_conn: Plug.Test.init_test_session(build_conn(), %{"auth_token" => student_token})}
  end

  test "restricts /users module routes, navigation links, and mutations to admin users", %{
    admin_conn: admin_conn,
    student_conn: student_conn
  } do
    {:ok, admin_dash, _} = live(admin_conn, "/")
    assert has_element?(admin_dash, "#nav-users-link")
    assert has_element?(admin_dash, "#dashboard-go-users")
    assert has_element?(admin_dash, "#dashboard-card-users")

    {:ok, student_dash, _} = live(student_conn, "/")
    refute has_element?(student_dash, "#nav-users-link")
    refute has_element?(student_dash, "#dashboard-go-users")
    refute has_element?(student_dash, "#dashboard-card-users")

    for path <- ["/users", "/users/new", "/users/1", "/users/1/edit", "/users/1/password"] do
      assert {:error, {:redirect, %{to: "/", flash: %{"error" => _}}}} = live(student_conn, path)
    end

    non_admin_socket = %Phoenix.LiveView.Socket{
      endpoint: @endpoint,
      assigns: %{__changed__: %{}, flash: %{}, current_scope: %{admin?: false}}
    }

    for action <- [:new, :edit] do
      res =
        EnfermedadesAppWeb.UsersLiveActions.save_user(non_admin_socket, action, %{
          "name" => "Blocked"
        })

      assert res.assigns.form_error == "Solo un administrador puede realizar esta acción."
    end

    pwd_res =
      EnfermedadesAppWeb.UsersLiveActions.save_password(non_admin_socket, %{
        "current_password" => "a",
        "new_password" => "b"
      })

    assert pwd_res.assigns.form_error == "Solo un administrador puede realizar esta acción."
  end
end
