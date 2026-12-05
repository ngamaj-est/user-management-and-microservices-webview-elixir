defmodule EnfermedadesApp.Application.Users.Services.UserApplicationServiceTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Users.DTOs.{
    AuthUserResponseDTO,
    UserListResponseDTO,
    UserResponseDTO
  }

  alias EnfermedadesApp.Application.Users.Services.UserApplicationService
  alias EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException

  defmodule InMemoryRepo do
    @behaviour EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort

    def start_link(_opts), do: Agent.start_link(fn -> %{next_id: 1, users: %{}} end)
    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

    defp repo, do: Process.get(:svc_test_repo)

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
      Agent.get(repo(), fn state ->
        case Map.get(state.users, id) do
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
      Agent.get_and_update(repo(), fn state ->
        if Map.has_key?(state.users, id) do
          {:ok, %{state | users: Map.delete(state.users, id)}}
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
    Process.put(:svc_test_repo, repo)

    deps = [
      user_repository: InMemoryRepo,
      password_hasher: FakeHasher,
      token_provider: FakeTokenProvider,
      read_query: nil
    ]

    {:ok, deps: deps}
  end

  test "implements UserCommandPort, UserQueryPort, and UserAuthPort end-to-end", %{deps: deps} do
    assert {:ok, %UserResponseDTO{id: 1, email: "ana@example.com"}} =
             UserApplicationService.create_user(
               %{name: "Ana Perez", email: "ana@example.com", password: "Secret123*"},
               deps
             )

    assert {:ok, %UserResponseDTO{id: 1}} = UserApplicationService.get_user_by_id(1, deps)

    assert {:ok, %UserResponseDTO{id: 1}} =
             UserApplicationService.get_user_by_email("ANA@example.com", deps)

    assert {:ok, %UserListResponseDTO{total: 1, items: [%UserResponseDTO{id: 1}]}} =
             UserApplicationService.list_users(%{}, deps)

    assert {:ok, %UserResponseDTO{name: "Ana Maria", role: :admin}} =
             UserApplicationService.update_user(1, %{name: "Ana Maria", role: :admin}, deps)

    assert {:ok, %UserResponseDTO{status: :inactive}} =
             UserApplicationService.deactivate_user(1, deps)

    assert {:ok, %UserResponseDTO{status: :active}} =
             UserApplicationService.activate_user(1, deps)

    assert {:ok, %UserResponseDTO{id: 1}} =
             UserApplicationService.change_password(
               1,
               %{current_password: "Secret123*", new_password: "NewSecret123*"},
               deps
             )

    assert {:ok, %AuthUserResponseDTO{token: "jwt-1"}} =
             UserApplicationService.login(
               %{email: "ana@example.com", password: "NewSecret123*"},
               deps
             )

    assert :ok = UserApplicationService.delete_user(1, deps)
    assert {:error, %UserNotFoundException{}} = UserApplicationService.get_user_by_id(1, deps)
  end
end
