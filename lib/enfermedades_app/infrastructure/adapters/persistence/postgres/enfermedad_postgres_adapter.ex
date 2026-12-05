defmodule EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.EnfermedadPostgresAdapter do
  @moduledoc """
  PostgreSQL/Ecto outbound adapter implementing `EnfermedadRepositoryPort` and
  `EnfermedadReadQueryPort` for Enfermedad CRUDL persistence.
  """

  @behaviour EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort
  @behaviour EnfermedadesApp.Application.Enfermedades.Ports.Out.EnfermedadReadQueryPort

  import Ecto.Query

  alias EnfermedadesApp.Application.Enfermedades.DTOs.ListEnfermedadesQueryDTO
  alias EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum
  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadNotFoundException
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Mappers.EnfermedadPersistenceMapper

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.EnfermedadSchema
  alias EnfermedadesApp.Repo

  @default_limit 20
  @default_offset 0
  @boolean_filter_fields [:es_contagiosa, :es_cubierta_por_pos, :requiere_incapacidad]

  @impl EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort
  def create(%Enfermedad{} = enfermedad) do
    attrs = EnfermedadPersistenceMapper.to_schema_attrs(enfermedad)

    %EnfermedadSchema{}
    |> EnfermedadSchema.changeset(attrs)
    |> Repo.insert()
    |> handle_write_result()
  end

  @impl EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort
  def get_by_id(id) do
    case parse_positive_id(id) do
      {:ok, parsed_id} ->
        case Repo.get(EnfermedadSchema, parsed_id) do
          nil -> {:error, EnfermedadNotFoundException.exception(id: id)}
          schema -> {:ok, EnfermedadPersistenceMapper.to_domain(schema)}
        end

      :error ->
        {:error, EnfermedadNotFoundException.exception(id: id)}
    end
  end

  @impl EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort
  def get_by_nombre(nombre) when is_binary(nombre) do
    normalized = normalize_nombre(nombre)

    case Repo.get_by(EnfermedadSchema, nombre: normalized) do
      nil -> {:error, EnfermedadNotFoundException.exception(nombre: normalized)}
      schema -> {:ok, EnfermedadPersistenceMapper.to_domain(schema)}
    end
  end

  def get_by_nombre(nombre) do
    {:error, EnfermedadNotFoundException.exception(nombre: inspect(nombre))}
  end

  @impl EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort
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

  @impl EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort
  def update(%Enfermedad{id: id} = enfermedad) do
    with {:ok, parsed_id} <- parse_positive_id(id),
         %EnfermedadSchema{} = schema <- Repo.get(EnfermedadSchema, parsed_id) do
      attrs = EnfermedadPersistenceMapper.to_schema_attrs(enfermedad)

      schema
      |> EnfermedadSchema.changeset(attrs)
      |> Repo.update()
      |> handle_write_result()
    else
      _ -> {:error, EnfermedadNotFoundException.exception(id: id)}
    end
  end

  @impl EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort
  def delete(id) do
    with {:ok, parsed_id} <- parse_positive_id(id),
         %EnfermedadSchema{} = schema <- Repo.get(EnfermedadSchema, parsed_id),
         {:ok, _deleted} <- Repo.delete(schema) do
      :ok
    else
      {:error, _} = error -> error
      _ -> {:error, EnfermedadNotFoundException.exception(id: id)}
    end
  end

  @impl EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort
  def exists_by_nombre?(nombre) when is_binary(nombre) do
    normalized = normalize_nombre(nombre)

    from(e in EnfermedadSchema, where: e.nombre == ^normalized)
    |> Repo.exists?()
  end

  def exists_by_nombre?(_nombre), do: false

  @impl EnfermedadesApp.Application.Enfermedades.Ports.Out.EnfermedadReadQueryPort
  def list_paginated(%ListEnfermedadesQueryDTO{} = query_dto) do
    filters = ListEnfermedadesQueryDTO.to_filters(query_dto)
    base_query = build_filtered_query(filters)
    total = Repo.aggregate(base_query, :count, :id)
    offset = Map.get(filters, :offset, @default_offset)
    items = fetch_paginated_items(base_query, query_dto.per_page, offset)

    {:ok, %{items: items, total: total}}
  end

  def list_paginated(params) when is_map(params) do
    params
    |> ListEnfermedadesQueryDTO.from_params()
    |> list_paginated()
  end

  @impl EnfermedadesApp.Application.Enfermedades.Ports.Out.EnfermedadReadQueryPort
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
    base_query =
      EnfermedadSchema
      |> apply_nivel_gravedad_filter(Map.get(filters, :nivel_gravedad))
      |> apply_search_filter(Map.get(filters, :search))

    Enum.reduce(@boolean_filter_fields, base_query, fn field, query ->
      apply_boolean_filter(query, field, Map.get(filters, field))
    end)
  end

  defp fetch_paginated_items(base_query, limit_val, offset_val) do
    base_query
    |> order_by([e], asc: e.id)
    |> limit(^limit_val)
    |> offset(^offset_val)
    |> Repo.all()
    |> Enum.map(&EnfermedadPersistenceMapper.to_domain/1)
  end

  defp handle_write_result({:ok, schema}),
    do: {:ok, EnfermedadPersistenceMapper.to_domain(schema)}

  defp handle_write_result({:error, %Ecto.Changeset{} = changeset}) do
    {:error, EnfermedadPersistenceMapper.changeset_error_to_domain(changeset)}
  end

  defp apply_nivel_gravedad_filter(query, nil), do: query

  defp apply_nivel_gravedad_filter(query, raw_level) do
    case NivelGravedadEnum.parse(raw_level) do
      {:ok, level} ->
        level_label = NivelGravedadEnum.label(level)
        where(query, [e], e.nivel_gravedad == ^level_label)

      {:error, _} ->
        where(query, [e], false)
    end
  end

  defp apply_boolean_filter(query, _field, nil), do: query

  defp apply_boolean_filter(query, field, value) when is_boolean(value) do
    where(query, [e], field(e, ^field) == ^value)
  end

  defp apply_boolean_filter(query, field, value) when is_binary(value) do
    case value |> String.trim() |> String.downcase() do
      "true" -> apply_boolean_filter(query, field, true)
      "1" -> apply_boolean_filter(query, field, true)
      "false" -> apply_boolean_filter(query, field, false)
      "0" -> apply_boolean_filter(query, field, false)
      _ -> where(query, [e], false)
    end
  end

  defp apply_boolean_filter(query, _field, _invalid), do: where(query, [e], false)

  defp apply_search_filter(query, nil), do: query

  defp apply_search_filter(query, search) when is_binary(search) do
    case String.trim(search) do
      "" ->
        query

      trimmed ->
        pattern = "%#{escape_like(trimmed)}%"

        where(
          query,
          [e],
          ilike(e.nombre, ^pattern) or
            ilike(e.nombre_cientifico, ^pattern) or
            ilike(e.sintomas, ^pattern) or
            ilike(e.medicamentos, ^pattern)
        )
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

  defp normalize_nombre(nombre) do
    nombre
    |> String.trim()
    |> String.split(~r/\s+/u, trim: true)
    |> Enum.join(" ")
  end
end
