defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.EnfermedadListHttpResponseDTO do
  @moduledoc """
  HTTP/OpenAPI paginated enfermedad list response envelope (`%{data: [...], meta: %{...}}`).
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadListResponseDTO
  alias EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.EnfermedadHttpDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "EnfermedadListResponse",
    description: "Paginated list response containing enfermedad items and pagination metadata.",
    type: :object,
    required: [:data, :meta],
    properties: %{
      data: %Schema{type: :array, items: EnfermedadHttpDTO},
      meta: %Schema{
        type: :object,
        required: [:page, :per_page, :total, :total_pages],
        properties: %{
          page: %Schema{type: :integer, example: 1},
          per_page: %Schema{type: :integer, example: 20},
          total: %Schema{type: :integer, example: 6},
          total_pages: %Schema{type: :integer, example: 1}
        }
      }
    }
  })

  @doc """
  Maps an Application `EnfermedadListResponseDTO` into an `EnfermedadListHttpResponseDTO`.
  """
  @spec from_application(EnfermedadListResponseDTO.t()) :: t()
  def from_application(%EnfermedadListResponseDTO{} = dto) do
    total_pages = compute_total_pages(dto.total, dto.per_page)

    %__MODULE__{
      data: Enum.map(dto.items, &EnfermedadHttpDTO.from_application/1),
      meta: %{
        page: dto.page,
        per_page: dto.per_page,
        total: dto.total,
        total_pages: total_pages
      }
    }
  end

  defp compute_total_pages(0, _per_page), do: 0
  defp compute_total_pages(total, per_page) when per_page > 0, do: ceil(total / per_page)
  defp compute_total_pages(_total, _per_page), do: 0
end
