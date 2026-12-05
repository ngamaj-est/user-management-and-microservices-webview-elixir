defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.Mappers.UserHttpMapper do
  @moduledoc """
  Mapper between HTTP transport parameters/OpenAPI DTOs and Application
  layer DTOs or Domain exceptions for the User module.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{
    AuthUserResponseDTO,
    ChangePasswordDTO,
    CreateUserDTO,
    ListUsersQueryDTO,
    LoginUserDTO,
    UpdateUserDTO,
    UserListResponseDTO,
    UserResponseDTO
  }

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.{
    AuthHttpResponseDTO,
    ChangePasswordRequestDTO,
    CreateUserRequestDTO,
    ListUsersRequestDTO,
    LoginUserRequestDTO,
    UpdateUserRequestDTO,
    UserErrorHttpResponseDTO,
    UserHttpResponseDTO,
    UserListHttpResponseDTO
  }

  @doc """
  Extracts user payload params, supporting both flat JSON bodies and `%{"user" => ...}` wrappers.
  """
  @spec extract_body_params(map()) :: map()
  def extract_body_params(%{"user" => user_params}) when is_map(user_params), do: user_params
  def extract_body_params(%{user: user_params}) when is_map(user_params), do: user_params
  def extract_body_params(params) when is_map(params), do: Map.drop(params, ["id", :id])
  def extract_body_params(_params), do: %{}

  @doc """
  Maps HTTP create payload or request struct to `CreateUserDTO`.
  """
  @spec to_create_dto(CreateUserRequestDTO.t() | map()) :: CreateUserDTO.t()
  def to_create_dto(%CreateUserRequestDTO{} = dto) do
    CreateUserRequestDTO.to_application_dto(dto)
  end

  def to_create_dto(params) when is_map(params) do
    params
    |> extract_body_params()
    |> CreateUserRequestDTO.to_application_dto()
  end

  @doc """
  Maps HTTP update payload or request struct to `UpdateUserDTO`.
  """
  @spec to_update_dto(UpdateUserRequestDTO.t() | map()) :: UpdateUserDTO.t()
  def to_update_dto(%UpdateUserRequestDTO{} = dto) do
    UpdateUserRequestDTO.to_application_dto(dto)
  end

  def to_update_dto(params) when is_map(params) do
    params
    |> extract_body_params()
    |> UpdateUserRequestDTO.to_application_dto()
  end

  @doc """
  Maps HTTP query parameters or request struct to `ListUsersQueryDTO`.
  """
  @spec to_list_query_dto(ListUsersRequestDTO.t() | map()) :: ListUsersQueryDTO.t()
  def to_list_query_dto(params_or_dto), do: ListUsersRequestDTO.to_application_dto(params_or_dto)

  @doc """
  Maps HTTP change-password payload or request struct to `ChangePasswordDTO`.
  """
  @spec to_change_password_dto(ChangePasswordRequestDTO.t() | map()) :: ChangePasswordDTO.t()
  def to_change_password_dto(%ChangePasswordRequestDTO{} = dto) do
    ChangePasswordRequestDTO.to_application_dto(dto)
  end

  def to_change_password_dto(params) when is_map(params) do
    params
    |> extract_body_params()
    |> ChangePasswordRequestDTO.to_application_dto()
  end

  @doc """
  Maps HTTP login credentials payload or request struct to `LoginUserDTO`.
  """
  @spec to_login_dto(LoginUserRequestDTO.t() | map()) :: LoginUserDTO.t()
  def to_login_dto(params_or_dto), do: LoginUserRequestDTO.to_application_dto(params_or_dto)

  @doc """
  Maps an Application `UserResponseDTO` into a `UserHttpResponseDTO`.
  """
  @spec to_http_response(UserResponseDTO.t()) :: UserHttpResponseDTO.t()
  def to_http_response(%UserResponseDTO{} = dto), do: UserHttpResponseDTO.from_application(dto)

  @doc """
  Maps an Application `UserListResponseDTO` into a `UserListHttpResponseDTO`.
  """
  @spec to_http_list_response(UserListResponseDTO.t()) :: UserListHttpResponseDTO.t()
  def to_http_list_response(%UserListResponseDTO{} = dto) do
    UserListHttpResponseDTO.from_application(dto)
  end

  @doc """
  Maps an Application `AuthUserResponseDTO` into an `AuthHttpResponseDTO`.
  """
  @spec to_auth_http_response(AuthUserResponseDTO.t()) :: AuthHttpResponseDTO.t()
  def to_auth_http_response(%AuthUserResponseDTO{} = dto) do
    AuthHttpResponseDTO.from_application(dto)
  end

  @doc """
  Maps a Domain exception or error term into `{http_status, UserErrorHttpResponseDTO.t()}`.
  """
  @spec to_error_response(term()) :: {pos_integer(), UserErrorHttpResponseDTO.t()}
  def to_error_response(error) do
    {UserErrorHttpResponseDTO.http_status(error), UserErrorHttpResponseDTO.from_error(error)}
  end
end
