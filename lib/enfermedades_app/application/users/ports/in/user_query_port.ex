defmodule EnfermedadesApp.Application.Users.Ports.In.UserQueryPort do
  @moduledoc """
  Inbound (driving) application port for User read and list queries.

  Web/API adapters depend on this port to retrieve User projections without
  coupling to concrete query handlers or repository implementations.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{
    ListUsersQueryDTO,
    UserListResponseDTO,
    UserResponseDTO
  }

  @type user_id :: integer() | String.t()

  @doc """
  Retrieves a single User by unique identifier.
  """
  @callback get_user_by_id(user_id(), keyword()) ::
              {:ok, UserResponseDTO.t()} | {:error, term()}

  @doc """
  Retrieves a single User by email address.
  """
  @callback get_user_by_email(String.t(), keyword()) ::
              {:ok, UserResponseDTO.t()} | {:error, term()}

  @doc """
  Retrieves a filtered and paginated list of Users.
  """
  @callback list_users(ListUsersQueryDTO.t() | map(), keyword()) ::
              {:ok, UserListResponseDTO.t()} | {:error, term()}
end
