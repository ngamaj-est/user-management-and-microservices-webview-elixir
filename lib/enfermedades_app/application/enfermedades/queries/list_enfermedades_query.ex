defmodule EnfermedadesApp.Application.Enfermedades.Queries.ListEnfermedadesQuery do
  @moduledoc """
  Application query that retrieves a filtered, paginated list of Enfermedades.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    EnfermedadListResponseDTO,
    ListEnfermedadesQueryDTO
  }

  alias EnfermedadesApp.Application.Enfermedades.EnfermedadSupport
  alias EnfermedadesApp.Application.Enfermedades.Mappers.EnfermedadMapper

  @doc """
  Executes the enfermedad list query from a `ListEnfermedadesQueryDTO` or parameter map.
  """
  @spec execute(ListEnfermedadesQueryDTO.t() | map(), keyword()) ::
          {:ok, EnfermedadListResponseDTO.t()} | {:error, term()}
  def execute(dto_or_params \\ %ListEnfermedadesQueryDTO{}, opts \\ [])

  def execute(%ListEnfermedadesQueryDTO{} = query_dto, opts) when is_list(opts) do
    with {:ok, %{items: items, total: total}} <- fetch_enfermedades(query_dto, opts) do
      {:ok,
       EnfermedadMapper.to_list_response(items,
         page: query_dto.page,
         per_page: query_dto.per_page,
         total: total
       )}
    end
  end

  def execute(params, opts) when is_map(params) and is_list(opts) do
    params
    |> EnfermedadMapper.to_list_query_dto()
    |> execute(opts)
  end

  defp fetch_enfermedades(query_dto, opts) do
    case EnfermedadSupport.resolve_optional_adapter(
           opts,
           :read_query,
           :enfermedad_read_query_adapter
         ) do
      nil ->
        repo =
          EnfermedadSupport.resolve_adapter!(
            opts,
            :enfermedad_repository,
            :enfermedad_repository_adapter,
            :disease_repository_adapter
          )

        filters = EnfermedadMapper.to_list_filters(query_dto)

        with {:ok, items} <- repo.list(filters) do
          {:ok, %{items: items, total: length(items)}}
        end

      read_query ->
        read_query.list_paginated(query_dto)
    end
  end
end
