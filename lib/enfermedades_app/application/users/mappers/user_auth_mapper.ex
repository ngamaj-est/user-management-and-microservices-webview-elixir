defmodule EnfermedadesApp.Application.Users.Mappers.UserAuthMapper do
  @moduledoc """
  Mapper between `User` authentication domain concepts and Auth/Password DTOs.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{
    AuthUserResponseDTO,
    ChangePasswordDTO,
    LoginUserDTO
  }

  alias EnfermedadesApp.Domain.Users.Models.User

  @doc """
  Maps external params into a `LoginUserDTO`.
  """
  @spec to_login_dto(map() | term()) :: LoginUserDTO.t()
  def to_login_dto(params), do: LoginUserDTO.from_params(params)

  @doc """
  Maps external params into a `ChangePasswordDTO`.
  """
  @spec to_change_password_dto(map() | term()) :: ChangePasswordDTO.t()
  def to_change_password_dto(params), do: ChangePasswordDTO.from_params(params)

  @doc """
  Maps a `User` entity and signed token into an `AuthUserResponseDTO`.
  """
  @spec to_auth_response(User.t(), String.t(), keyword()) :: AuthUserResponseDTO.t()
  def to_auth_response(%User{} = user, token, opts \\ [])
      when is_binary(token) and is_list(opts) do
    AuthUserResponseDTO.from_domain(user, token, opts)
  end

  @doc """
  Converts an `AuthUserResponseDTO` into a plain map.
  """
  @spec to_map(AuthUserResponseDTO.t()) :: map()
  def to_map(%AuthUserResponseDTO{} = dto), do: AuthUserResponseDTO.to_map(dto)
end
