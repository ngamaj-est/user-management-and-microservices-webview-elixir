defmodule EnfermedadesApp.Application.Users.Commands.DeactivateUserCommand do
  @moduledoc """
  Application command that deactivates a User account and emits `UserDeactivatedEvent`.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Application.Users.UserSupport
  alias EnfermedadesApp.Domain.Users.Enums.UserStatusEnum
  alias EnfermedadesApp.Domain.Users.Events.UserDeactivatedEvent
  alias EnfermedadesApp.Domain.Users.Models.User

  @doc """
  Deactivates the user identified by `user_id`.
  """
  @spec execute(integer() | String.t(), keyword()) ::
          {:ok, UserResponseDTO.t()} | {:error, term()}
  def execute(user_id, opts \\ []) when is_list(opts) do
    UserSupport.change_status(
      user_id,
      UserStatusEnum.inactive(),
      &User.deactivate/1,
      &UserDeactivatedEvent.new/1,
      opts
    )
  end
end
