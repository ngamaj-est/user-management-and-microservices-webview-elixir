defmodule EnfermedadesApp.Application.Users.Commands.ActivateUserCommand do
  @moduledoc """
  Application command that activates a User account and emits `UserActivatedEvent`.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Application.Users.UserSupport
  alias EnfermedadesApp.Domain.Users.Enums.UserStatusEnum
  alias EnfermedadesApp.Domain.Users.Events.UserActivatedEvent
  alias EnfermedadesApp.Domain.Users.Models.User

  @doc """
  Activates the user identified by `user_id`.
  """
  @spec execute(integer() | String.t(), keyword()) ::
          {:ok, UserResponseDTO.t()} | {:error, term()}
  def execute(user_id, opts \\ []) when is_list(opts) do
    UserSupport.change_status(
      user_id,
      UserStatusEnum.active(),
      &User.activate/1,
      &UserActivatedEvent.new/1,
      opts
    )
  end
end
