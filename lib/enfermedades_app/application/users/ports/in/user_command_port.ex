defmodule EnfermedadesApp.Application.Users.Ports.In.UserCommandPort do
  @moduledoc """
  Inbound (driving) application port for User write and lifecycle commands.

  Web/API adapters (Phoenix controllers, LiveViews, CLI) depend on this port to
  trigger state-changing User operations without coupling to command handlers.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{
    ChangePasswordDTO,
    CreateUserDTO,
    UpdateUserDTO,
    UserResponseDTO
  }

  @type user_id :: integer() | String.t()

  @doc """
  Creates a new User account.
  """
  @callback create_user(CreateUserDTO.t() | map(), keyword()) ::
              {:ok, UserResponseDTO.t()} | {:error, term()}

  @doc """
  Updates an existing User account.
  """
  @callback update_user(user_id(), UpdateUserDTO.t() | map(), keyword()) ::
              {:ok, UserResponseDTO.t()} | {:error, term()}

  @doc """
  Deletes a User account by identifier.
  """
  @callback delete_user(user_id(), keyword()) :: :ok | {:error, term()}

  @doc """
  Activates a User account.
  """
  @callback activate_user(user_id(), keyword()) ::
              {:ok, UserResponseDTO.t()} | {:error, term()}

  @doc """
  Deactivates a User account.
  """
  @callback deactivate_user(user_id(), keyword()) ::
              {:ok, UserResponseDTO.t()} | {:error, term()}

  @doc """
  Changes a User's password after verifying their current password.
  """
  @callback change_password(user_id(), ChangePasswordDTO.t() | map(), keyword()) ::
              {:ok, UserResponseDTO.t()} | {:error, term()}
end
