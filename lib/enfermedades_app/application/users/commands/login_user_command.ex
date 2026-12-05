defmodule EnfermedadesApp.Application.Users.Commands.LoginUserCommand do
  @moduledoc """
  Application command that authenticates a User and issues an auth token.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{AuthUserResponseDTO, LoginUserDTO}
  alias EnfermedadesApp.Application.Users.Mappers.UserAuthMapper
  alias EnfermedadesApp.Application.Users.UserSupport

  alias EnfermedadesApp.Domain.Users.Exceptions.{
    InvalidUserCredentialsException,
    UserNotFoundException
  }

  alias EnfermedadesApp.Domain.Users.Models.User
  alias EnfermedadesApp.Domain.Users.ValueObjects.Email

  @doc """
  Authenticates user credentials from a `LoginUserDTO` or parameter map.
  """
  @spec execute(LoginUserDTO.t() | map(), keyword()) ::
          {:ok, AuthUserResponseDTO.t()} | {:error, term()}
  def execute(dto_or_params, opts \\ [])

  def execute(%LoginUserDTO{} = dto, opts) when is_list(opts) do
    user_repo = UserSupport.resolve_adapter!(opts, :user_repository, :user_repository_adapter)
    hasher = UserSupport.resolve_adapter!(opts, :password_hasher, :password_hasher_adapter)
    token_provider = UserSupport.resolve_adapter!(opts, :token_provider, :token_provider_adapter)

    with {:ok, email} <- validate_login_inputs(dto),
         {:ok, user} <- fetch_user_for_login(user_repo, email),
         :ok <- verify_password(hasher, dto.password, user),
         :ok <- User.ensure_active(user),
         {:ok, token} <- token_provider.generate_token(user) do
      {:ok, UserAuthMapper.to_auth_response(user, token)}
    end
  end

  def execute(params, opts) when is_map(params) and is_list(opts) do
    params
    |> UserAuthMapper.to_login_dto()
    |> execute(opts)
  end

  defp validate_login_inputs(%LoginUserDTO{email: raw_email, password: password})
       when is_binary(password) and password != "" do
    case Email.new(raw_email) do
      {:ok, %Email{value: normalized}} -> {:ok, normalized}
      {:error, _} -> {:error, InvalidUserCredentialsException.exception([])}
    end
  end

  defp validate_login_inputs(_dto), do: {:error, InvalidUserCredentialsException.exception([])}

  defp fetch_user_for_login(user_repo, email) do
    case user_repo.get_by_email(email) do
      {:ok, user} ->
        {:ok, user}

      {:error, %UserNotFoundException{}} ->
        {:error, InvalidUserCredentialsException.exception(email: email)}

      {:error, _} = error ->
        error
    end
  end

  defp verify_password(hasher, raw_password, user) do
    if hasher.verify_password(raw_password, user.password_hash) do
      :ok
    else
      {:error, InvalidUserCredentialsException.exception(email: user.email)}
    end
  end
end
