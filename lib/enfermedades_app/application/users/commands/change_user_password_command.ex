defmodule EnfermedadesApp.Application.Users.Commands.ChangeUserPasswordCommand do
  @moduledoc """
  Application command that verifies the current password, updates the User's
  password hash, and emits `UserPasswordChangedEvent`.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{ChangePasswordDTO, UserResponseDTO}
  alias EnfermedadesApp.Application.Users.UserSupport
  alias EnfermedadesApp.Domain.Users.Events.UserPasswordChangedEvent
  alias EnfermedadesApp.Domain.Users.Exceptions.InvalidUserCredentialsException
  alias EnfermedadesApp.Domain.Users.Models.User

  @doc """
  Changes the password for `user_id` after verifying `current_password`.
  """
  @spec execute(integer() | String.t(), ChangePasswordDTO.t() | map(), keyword()) ::
          {:ok, UserResponseDTO.t()} | {:error, term()}
  def execute(user_id, dto_or_params, opts \\ [])

  def execute(user_id, %ChangePasswordDTO{} = dto, opts) when is_list(opts) do
    user_repo = UserSupport.resolve_adapter!(opts, :user_repository, :user_repository_adapter)
    hasher = UserSupport.resolve_adapter!(opts, :password_hasher, :password_hasher_adapter)

    with {:ok, user} <- user_repo.get_by_id(user_id),
         :ok <- User.ensure_active(user),
         :ok <- verify_current_password(hasher, dto.current_password, user),
         :ok <- UserSupport.validate_raw_password(dto.new_password),
         new_hash <- hasher.hash_password(dto.new_password),
         {:ok, updated} <- User.change_password(user, new_hash),
         {:ok, saved} <- user_repo.update(updated),
         :ok <- UserSupport.publish_event(UserPasswordChangedEvent.new(saved), opts) do
      response = UserResponseDTO.from_domain(saved)
      _ = UserSupport.notify(:notify_password_changed, response, opts)
      {:ok, response}
    end
  end

  def execute(user_id, params, opts) when is_map(params) and is_list(opts) do
    execute(user_id, ChangePasswordDTO.from_params(params), opts)
  end

  defp verify_current_password(hasher, current_password, user)
       when is_binary(current_password) and current_password != "" do
    if hasher.verify_password(current_password, user.password_hash) do
      :ok
    else
      {:error, InvalidUserCredentialsException.exception(email: user.email)}
    end
  end

  defp verify_current_password(_hasher, _current_password, user) do
    {:error, InvalidUserCredentialsException.exception(email: user.email)}
  end
end
