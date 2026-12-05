defmodule EnfermedadesApp.Application.Users.Commands.UpdateUserCommand do
  @moduledoc """
  Application command that applies partial updates to an existing User and
  publishes `UserUpdatedEvent` (plus `UserPasswordChangedEvent` when password changes).
  """

  alias EnfermedadesApp.Application.Users.DTOs.{UpdateUserDTO, UserResponseDTO}
  alias EnfermedadesApp.Application.Users.Mappers.{UserEventMapper, UserMapper}
  alias EnfermedadesApp.Application.Users.UserSupport
  alias EnfermedadesApp.Domain.Users.Exceptions.UserAlreadyExistsException
  alias EnfermedadesApp.Domain.Users.Models.User

  @doc """
  Executes user update for `user_id` using an `UpdateUserDTO` or parameter map.
  """
  @spec execute(integer() | String.t(), UpdateUserDTO.t() | map(), keyword()) ::
          {:ok, UserResponseDTO.t()} | {:error, term()}
  def execute(user_id, dto_or_params, opts \\ [])

  def execute(user_id, %UpdateUserDTO{} = dto, opts) when is_list(opts) do
    user_repo = UserSupport.resolve_adapter!(opts, :user_repository, :user_repository_adapter)
    domain_attrs = UserMapper.to_update_attrs(dto)

    with {:ok, existing} <- user_repo.get_by_id(user_id),
         {:ok, domain_attrs} <- validate_unique_email_change(user_repo, existing, domain_attrs),
         {:ok, domain_attrs, password_changed?} <- maybe_hash_password(dto, domain_attrs, opts),
         {:ok, updated} <- User.update(existing, domain_attrs),
         {:ok, saved} <- user_repo.update(updated),
         :ok <- publish_events(existing, saved, password_changed?, opts) do
      {:ok, UserMapper.to_response(saved)}
    end
  end

  def execute(user_id, params, opts) when is_map(params) and is_list(opts) do
    execute(user_id, UserMapper.to_update_dto(params), opts)
  end

  defp validate_unique_email_change(user_repo, existing, %{email: raw_email} = attrs) do
    with {:ok, normalized} <- UserSupport.validate_email(raw_email) do
      if normalized != existing.email and user_repo.exists_by_email?(normalized) do
        {:error, UserAlreadyExistsException.exception(email: normalized)}
      else
        {:ok, Map.put(attrs, :email, normalized)}
      end
    end
  end

  defp validate_unique_email_change(_user_repo, _existing, attrs), do: {:ok, attrs}

  defp maybe_hash_password(%UpdateUserDTO{} = dto, attrs, opts) do
    if password_provided?(dto) do
      hasher = UserSupport.resolve_adapter!(opts, :password_hasher, :password_hasher_adapter)

      with :ok <- UserSupport.validate_raw_password(dto.password) do
        hash = hasher.hash_password(dto.password)
        {:ok, Map.put(attrs, :password_hash, hash), true}
      end
    else
      {:ok, attrs, false}
    end
  end

  defp password_provided?(%UpdateUserDTO{provided_fields: fields}) when is_list(fields) do
    :password in fields
  end

  defp password_provided?(%UpdateUserDTO{password: password}), do: not is_nil(password)

  defp publish_events(existing, saved, password_changed?, opts) do
    with :ok <-
           UserSupport.publish_event(
             UserEventMapper.to_updated_event(saved, previous_user: existing),
             opts
           ) do
      if password_changed? do
        UserSupport.publish_event(UserEventMapper.to_password_changed_event(saved), opts)
      else
        :ok
      end
    end
  end
end
