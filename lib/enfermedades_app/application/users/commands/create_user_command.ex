defmodule EnfermedadesApp.Application.Users.Commands.CreateUserCommand do
  @moduledoc """
  Application command that validates, hashes credentials, persists a new User,
  and publishes `UserCreatedEvent`.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{CreateUserDTO, UserResponseDTO}
  alias EnfermedadesApp.Application.Users.UserSupport
  alias EnfermedadesApp.Domain.Users.Events.UserCreatedEvent
  alias EnfermedadesApp.Domain.Users.Exceptions.UserAlreadyExistsException
  alias EnfermedadesApp.Domain.Users.Models.User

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
         {:ok, user} <- build_user(dto, normalized_email, password_hash),
         {:ok, saved_user} <- user_repo.create(user),
         :ok <- UserSupport.publish_event(UserCreatedEvent.new(saved_user), opts) do
      response = UserResponseDTO.from_domain(saved_user)
      _ = UserSupport.notify(:notify_welcome, response, opts)
      {:ok, response}
    end
  end

  def execute(params, opts) when is_map(params) and is_list(opts) do
    params
    |> CreateUserDTO.from_params()
    |> execute(opts)
  end

  defp ensure_email_available(user_repo, email) do
    if user_repo.exists_by_email?(email) do
      {:error, UserAlreadyExistsException.exception(email: email)}
    else
      :ok
    end
  end

  defp build_user(dto, email, password_hash) do
    User.create(%{
      name: dto.name,
      email: email,
      password_hash: password_hash,
      role: dto.role,
      role_id: dto.role_id,
      status: dto.status
    })
  end
end
