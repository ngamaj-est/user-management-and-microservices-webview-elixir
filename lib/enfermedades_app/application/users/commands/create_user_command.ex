defmodule EnfermedadesApp.Application.Users.Commands.CreateUserCommand do
  @moduledoc """
  Application command that validates, hashes credentials, persists a new User,
  and publishes `UserCreatedEvent`.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{CreateUserDTO, UserResponseDTO}
  alias EnfermedadesApp.Application.Users.Mappers.{UserEventMapper, UserMapper}
  alias EnfermedadesApp.Application.Users.UserSupport
  alias EnfermedadesApp.Domain.Users.Exceptions.UserAlreadyExistsException

  @doc """
  Executes user creation from a `CreateUserDTO` or parameter map.
  """
  @spec execute(CreateUserDTO.t() | map(), keyword()) ::
          {:ok, UserResponseDTO.t()} | {:error, term()}
  def execute(dto_or_params, opts \\ [])

  def execute(%CreateUserDTO{} = dto, opts) when is_list(opts) do
    user_repo = UserSupport.resolve_adapter!(opts, :user_repository, :user_repository_adapter)
    hasher = UserSupport.resolve_adapter!(opts, :password_hasher, :password_hasher_adapter)

    with {:ok, normalized_email} <- UserSupport.validate_email(dto.email),
         :ok <- ensure_email_available(user_repo, normalized_email),
         :ok <- UserSupport.validate_raw_password(dto.password),
         password_hash <- hasher.hash_password(dto.password),
         {:ok, user} <- UserMapper.to_domain(dto, password_hash, %{email: normalized_email}),
         {:ok, saved_user} <- user_repo.create(user),
         :ok <- UserSupport.publish_event(UserEventMapper.to_created_event(saved_user), opts) do
      response = UserMapper.to_response(saved_user)
      _ = UserSupport.notify(:notify_welcome, response, opts)
      {:ok, response}
    end
  end

  def execute(params, opts) when is_map(params) and is_list(opts) do
    params
    |> UserMapper.to_create_dto()
    |> execute(opts)
  end

  defp ensure_email_available(user_repo, email) do
    if user_repo.exists_by_email?(email) do
      {:error, UserAlreadyExistsException.exception(email: email)}
    else
      :ok
    end
  end
end
