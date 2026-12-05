defmodule EnfermedadesApp.Application.Users.Queries.ListUsersQuery do
  @moduledoc """
  Application query that retrieves a filtered, paginated list of Users.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{ListUsersQueryDTO, UserListResponseDTO}
  alias EnfermedadesApp.Application.Users.Mappers.UserMapper
  alias EnfermedadesApp.Application.Users.UserSupport

  @doc """
  Executes the user list query from a `ListUsersQueryDTO` or parameter map.
  """
  @spec execute(ListUsersQueryDTO.t() | map(), keyword()) ::
          {:ok, UserListResponseDTO.t()} | {:error, term()}
  def execute(dto_or_params \\ %ListUsersQueryDTO{}, opts \\ [])

  def execute(%ListUsersQueryDTO{} = query_dto, opts) when is_list(opts) do
    with {:ok, %{items: items, total: total}} <- fetch_users(query_dto, opts) do
      {:ok,
       UserMapper.to_list_response(items,
         page: query_dto.page,
         per_page: query_dto.per_page,
         total: total
       )}
    end
  end

  def execute(params, opts) when is_map(params) and is_list(opts) do
    params
    |> UserMapper.to_list_query_dto()
    |> execute(opts)
  end

  defp fetch_users(query_dto, opts) do
    case UserSupport.resolve_optional_adapter(opts, :read_query, :user_read_query_adapter) do
      nil ->
        user_repo = UserSupport.resolve_adapter!(opts, :user_repository, :user_repository_adapter)
        filters = UserMapper.to_list_filters(query_dto)

        with {:ok, items} <- user_repo.list(filters) do
          {:ok, %{items: items, total: length(items)}}
        end

      read_query ->
        read_query.list_paginated(query_dto)
    end
  end
end
