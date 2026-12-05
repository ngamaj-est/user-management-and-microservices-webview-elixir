defmodule EnfermedadesApp.Application.Users.Mappers.UserMapper do
  @moduledoc """
  Bidirectional mapper between `User` domain entities and Application CRUDL DTOs.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{
    CreateUserDTO,
    ListUsersQueryDTO,
    UpdateUserDTO,
    UserListResponseDTO,
    UserResponseDTO
  }

  alias EnfermedadesApp.Domain.Users.Exceptions.InvalidUserDataException
  alias EnfermedadesApp.Domain.Users.Models.User

  @doc """
  Maps external params into a `CreateUserDTO`.
  """
  @spec to_create_dto(map() | term()) :: CreateUserDTO.t()
  def to_create_dto(params), do: CreateUserDTO.from_params(params)

  @doc """
  Maps external params into an `UpdateUserDTO`.
  """
  @spec to_update_dto(map() | term()) :: UpdateUserDTO.t()
  def to_update_dto(params), do: UpdateUserDTO.from_params(params)

  @doc """
  Maps external query params into a `ListUsersQueryDTO`.
  """
  @spec to_list_query_dto(map() | term()) :: ListUsersQueryDTO.t()
  def to_list_query_dto(params), do: ListUsersQueryDTO.from_params(params)

  @doc """
  Builds a validated `User` domain entity from a `CreateUserDTO` and hashed password.
  """
  @spec to_domain(CreateUserDTO.t(), String.t(), map()) ::
          {:ok, User.t()} | {:error, %InvalidUserDataException{}}
  def to_domain(%CreateUserDTO{} = dto, password_hash, extra_attrs \\ %{})
      when is_binary(password_hash) and is_map(extra_attrs) do
    dto
    |> to_create_attrs(password_hash)
    |> Map.merge(extra_attrs)
    |> User.create()
  end

  @doc """
  Extracts domain creation attributes from a `CreateUserDTO` and hashed password.
  """
  @spec to_create_attrs(CreateUserDTO.t(), String.t()) :: map()
  def to_create_attrs(%CreateUserDTO{} = dto, password_hash) when is_binary(password_hash) do
    %{
      name: dto.name,
      email: dto.email,
      password_hash: password_hash,
      role: dto.role,
      role_id: dto.role_id,
      status: dto.status
    }
  end

  @doc """
  Extracts domain update attributes from an `UpdateUserDTO`, merging optional overrides.
  """
  @spec to_update_attrs(UpdateUserDTO.t(), map()) :: map()
  def to_update_attrs(%UpdateUserDTO{} = dto, extra_attrs \\ %{}) when is_map(extra_attrs) do
    dto
    |> UpdateUserDTO.to_domain_attrs()
    |> Map.merge(extra_attrs)
  end

  @doc """
  Applies an `UpdateUserDTO` onto an existing `User` entity.
  """
  @spec apply_update(User.t(), UpdateUserDTO.t(), map()) ::
          {:ok, User.t()} | {:error, %InvalidUserDataException{}}
  def apply_update(%User{} = user, %UpdateUserDTO{} = dto, extra_attrs \\ %{})
      when is_map(extra_attrs) do
    User.update(user, to_update_attrs(dto, extra_attrs))
  end

  @doc """
  Converts a `ListUsersQueryDTO` into repository filter options.
  """
  @spec to_list_filters(ListUsersQueryDTO.t()) :: map()
  def to_list_filters(%ListUsersQueryDTO{} = dto), do: ListUsersQueryDTO.to_filters(dto)

  @doc """
  Maps a `User` domain entity into a `UserResponseDTO`.
  """
  @spec to_response(User.t()) :: UserResponseDTO.t()
  def to_response(%User{} = user), do: UserResponseDTO.from_domain(user)

  @doc """
  Maps a list of `User` domain entities into a list of `UserResponseDTO` structs.
  """
  @spec to_response_list([User.t()]) :: [UserResponseDTO.t()]
  def to_response_list(users) when is_list(users), do: UserResponseDTO.from_domain_list(users)

  @doc """
  Maps a list of `User` domain entities and pagination metadata into a `UserListResponseDTO`.
  """
  @spec to_list_response([User.t()], keyword() | map()) :: UserListResponseDTO.t()
  def to_list_response(users, meta \\ [])
      when is_list(users) and (is_list(meta) or is_map(meta)) do
    UserListResponseDTO.from_domain(users, meta)
  end

  @doc """
  Converts a response DTO into a plain map for adapter serialization.
  """
  @spec to_map(UserResponseDTO.t() | UserListResponseDTO.t()) :: map()
  def to_map(%UserResponseDTO{} = dto), do: UserResponseDTO.to_map(dto)
  def to_map(%UserListResponseDTO{} = dto), do: UserListResponseDTO.to_map(dto)
end
