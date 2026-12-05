defmodule EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.UserPostgresAdapter do
  @moduledoc """
  PostgreSQL/Ecto outbound adapter implementing `UserRepositoryPort` and
  `UserReadQueryPort` for User CRUDL persistence.
  """

  @behaviour EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort
  @behaviour EnfermedadesApp.Application.Users.Ports.Out.UserReadQueryPort

  import Ecto.Query

  alias EnfermedadesApp.Application.Users.DTOs.ListUsersQueryDTO
  alias EnfermedadesApp.Domain.Users.Enums.{UserRoleEnum, UserStatusEnum}
  alias EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException
  alias EnfermedadesApp.Domain.Users.Models.User

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Mappers.UserPersistenceMapper

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.UserSchema
  alias EnfermedadesApp.Repo

  @default_limit 20
  @default_offset 0

  @impl EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort
  def create(%User{} = user) do
    attrs = UserPersistenceMapper.to_schema_attrs(user)

    %UserSchema{}
    |> UserSchema.changeset(attrs)
    |> Repo.insert()
    |> handle_write_result()
  end

  @impl EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort
  def get_by_id(id) do
    case parse_positive_id(id) do
      {:ok, parsed_id} ->
        case Repo.get(UserSchema, parsed_id) do
          nil -> {:error, UserNotFoundException.exception(id: id)}
          schema -> {:ok, UserPersistenceMapper.to_domain(schema)}
        end

      :error ->
        {:error, UserNotFoundException.exception(id: id)}
    end
  end

  @impl EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort
  def get_by_email(email) when is_binary(email) do
    normalized = normalize_email(email)

    case Repo.get_by(UserSchema, email: normalized) do
      nil -> {:error, UserNotFoundException.exception(email: normalized)}
      schema -> {:ok, UserPersistenceMapper.to_domain(schema)}
    end
  end

  def get_by_email(email), do: {:error, UserNotFoundException.exception(email: inspect(email))}

  @impl EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort
  def list(filters) when is_map(filters) or is_list(filters) do
    filters_map = Map.new(filters)
    limit = Map.get(filters_map, :limit, @default_limit)
    offset = Map.get(filters_map, :offset, @default_offset)

    items =
      filters_map
      |> build_filtered_query()
      |> fetch_paginated_items(limit, offset)

    {:ok, items}
  end

  @impl EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort
  def update(%User{id: id} = user) do
    with {:ok, parsed_id} <- parse_positive_id(id),
         %UserSchema{} = schema <- Repo.get(UserSchema, parsed_id) do
      attrs = UserPersistenceMapper.to_schema_attrs(user)

      schema
      |> UserSchema.changeset(attrs)
      |> Repo.update()
      |> handle_write_result()
    else
      _ -> {:error, UserNotFoundException.exception(id: id)}
    end
  end

  @impl EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort
  def delete(id) do
    with {:ok, parsed_id} <- parse_positive_id(id),
         %UserSchema{} = schema <- Repo.get(UserSchema, parsed_id),
         {:ok, _deleted} <- Repo.delete(schema) do
      :ok
    else
      {:error, _} = error -> error
      _ -> {:error, UserNotFoundException.exception(id: id)}
    end
  end

  @impl EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort
  def exists_by_email?(email) when is_binary(email) do
    normalized = normalize_email(email)

    from(u in UserSchema, where: u.email == ^normalized)
    |> Repo.exists?()
  end

  def exists_by_email?(_email), do: false

  @impl EnfermedadesApp.Application.Users.Ports.Out.UserReadQueryPort
  def list_paginated(%ListUsersQueryDTO{} = query_dto) do
    filters = ListUsersQueryDTO.to_filters(query_dto)
    base_query = build_filtered_query(filters)
    total = Repo.aggregate(base_query, :count, :id)
    offset = Map.get(filters, :offset, @default_offset)
    items = fetch_paginated_items(base_query, query_dto.per_page, offset)

    {:ok, %{items: items, total: total}}
  end

  @impl EnfermedadesApp.Application.Users.Ports.Out.UserReadQueryPort
  def count(filters) when is_map(filters) or is_list(filters) do
    total =
      filters
      |> Map.new()
      |> build_filtered_query()
      |> Repo.aggregate(:count, :id)

    {:ok, total}
  end

  @doc """
  Builds a composable `Ecto.Query` from filter attributes (exposed for unit testing).
  """
  @spec build_filtered_query(map()) :: Ecto.Query.t()
  def build_filtered_query(filters) when is_map(filters) do
    UserSchema
    |> apply_status_filter(Map.get(filters, :status))
    |> apply_role_filter(Map.get(filters, :role), Map.get(filters, :role_id))
    |> apply_search_filter(Map.get(filters, :search))
  end

  defp fetch_paginated_items(base_query, limit_val, offset_val) do
    base_query
    |> order_by([u], asc: u.id)
    |> limit(^limit_val)
    |> offset(^offset_val)
    |> Repo.all()
    |> Enum.map(&UserPersistenceMapper.to_domain/1)
  end

  defp handle_write_result({:ok, schema}), do: {:ok, UserPersistenceMapper.to_domain(schema)}

  defp handle_write_result({:error, %Ecto.Changeset{} = changeset}) do
    {:error, UserPersistenceMapper.changeset_error_to_domain(changeset)}
  end

  defp apply_status_filter(query, nil), do: query

  defp apply_status_filter(query, raw_status) do
    case UserStatusEnum.parse(raw_status) do
      {:ok, status} ->
        status_str = Atom.to_string(status)
        where(query, [u], u.status == ^status_str)

      {:error, _} ->
        where(query, [u], false)
    end
  end

  defp apply_role_filter(query, nil, nil), do: query

  defp apply_role_filter(query, raw_role, raw_role_id) do
    candidate = if is_nil(raw_role), do: raw_role_id, else: raw_role

    case UserRoleEnum.parse(candidate) do
      {:ok, role} ->
        role_id = UserRoleEnum.to_id(role)
        where(query, [u], u.role_id == ^role_id)

      {:error, _} ->
        where(query, [u], false)
    end
  end

  defp apply_search_filter(query, nil), do: query

  defp apply_search_filter(query, search) when is_binary(search) do
    case String.trim(search) do
      "" ->
        query

      trimmed ->
        pattern = "%#{escape_like(trimmed)}%"
        where(query, [u], ilike(u.name, ^pattern) or ilike(u.email, ^pattern))
    end
  end

  defp apply_search_filter(query, _), do: query

  defp escape_like(term) do
    term
    |> String.replace("\\", "\\\\")
    |> String.replace("%", "\\%")
    |> String.replace("_", "\\_")
  end

  defp parse_positive_id(id) when is_integer(id) and id > 0, do: {:ok, id}

  defp parse_positive_id(id) when is_binary(id) do
    case Integer.parse(String.trim(id)) do
      {parsed, ""} when parsed > 0 -> {:ok, parsed}
      _ -> :error
    end
  end

  defp parse_positive_id(_), do: :error

  defp normalize_email(email), do: email |> String.trim() |> String.downcase()
end
