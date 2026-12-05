defmodule EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadListResponseDTO do
  @moduledoc """
  Output DTO representing a paginated list of Enfermedades for CRUDL list endpoints.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadResponseDTO
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @derive Jason.Encoder

  @type t :: %__MODULE__{
          items: [EnfermedadResponseDTO.t()],
          page: pos_integer(),
          per_page: pos_integer(),
          total: non_neg_integer()
        }

  defstruct items: [], page: 1, per_page: 20, total: 0

  @doc """
  Builds an `EnfermedadListResponseDTO` from a list of `%Enfermedad{}` entities and optional metadata.
  """
  @spec from_domain([Enfermedad.t()], keyword() | map()) :: t()
  def from_domain(enfermedades, meta \\ [])
      when is_list(enfermedades) and (is_list(meta) or is_map(meta)) do
    meta_map = if is_map(meta), do: meta, else: Map.new(meta)
    items = EnfermedadResponseDTO.from_domain_list(enfermedades)

    %__MODULE__{
      items: items,
      page: Map.get(meta_map, :page, 1),
      per_page: Map.get(meta_map, :per_page, 20),
      total: Map.get(meta_map, :total, length(items))
    }
  end

  @doc """
  Converts the list DTO and its nested items into plain maps.
  """
  @spec to_map(t()) :: map()
  def to_map(%__MODULE__{} = dto) do
    %{
      items: Enum.map(dto.items, &EnfermedadResponseDTO.to_map/1),
      page: dto.page,
      per_page: dto.per_page,
      total: dto.total
    }
  end
end
