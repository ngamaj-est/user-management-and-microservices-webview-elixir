defmodule EnfermedadesApp.Application.Enfermedades.DTOs.ListEnfermedadesQueryDTO do
  @moduledoc """
  Input query DTO carrying filter and pagination options for listing Enfermedades.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadDTO

  @default_page 1
  @default_per_page 20
  @max_per_page 100
  @fields [
    :nivel_gravedad,
    :es_contagiosa,
    :es_cubierta_por_pos,
    :requiere_incapacidad,
    :search,
    :page,
    :per_page
  ]

  @type t :: %__MODULE__{
          nivel_gravedad: atom() | String.t() | nil,
          es_contagiosa: boolean() | term() | nil,
          es_cubierta_por_pos: boolean() | term() | nil,
          requiere_incapacidad: boolean() | term() | nil,
          search: String.t() | nil,
          page: pos_integer(),
          per_page: pos_integer()
        }

  defstruct nivel_gravedad: nil,
            es_contagiosa: nil,
            es_cubierta_por_pos: nil,
            requiere_incapacidad: nil,
            search: nil,
            page: @default_page,
            per_page: @default_per_page

  @doc """
  Builds a normalized `ListEnfermedadesQueryDTO` from query parameters.
  """
  @spec from_params(map() | term()) :: t()
  def from_params(params) when is_map(params) do
    {_present, attrs} = EnfermedadDTO.extract_params(params, @fields)

    %__MODULE__{
      nivel_gravedad: EnfermedadDTO.normalize_blank(Map.get(attrs, :nivel_gravedad)),
      es_contagiosa: EnfermedadDTO.parse_optional_boolean(Map.get(attrs, :es_contagiosa)),
      es_cubierta_por_pos:
        EnfermedadDTO.parse_optional_boolean(Map.get(attrs, :es_cubierta_por_pos)),
      requiere_incapacidad:
        EnfermedadDTO.parse_optional_boolean(Map.get(attrs, :requiere_incapacidad)),
      search: EnfermedadDTO.normalize_blank(Map.get(attrs, :search)),
      page:
        EnfermedadDTO.parse_bounded_pos_integer(Map.get(attrs, :page), @default_page, 1, 10_000),
      per_page:
        EnfermedadDTO.parse_bounded_pos_integer(
          Map.get(attrs, :per_page),
          @default_per_page,
          1,
          @max_per_page
        )
    }
  end

  def from_params(_params), do: %__MODULE__{}

  @doc """
  Converts the query DTO into a filter map for `EnfermedadRepositoryPort.list/1`,
  including computed `:limit` and `:offset`.
  """
  @spec to_filters(t()) :: map()
  def to_filters(%__MODULE__{} = dto) do
    %{
      nivel_gravedad: dto.nivel_gravedad,
      es_contagiosa: dto.es_contagiosa,
      es_cubierta_por_pos: dto.es_cubierta_por_pos,
      requiere_incapacidad: dto.requiere_incapacidad,
      search: dto.search,
      page: dto.page,
      per_page: dto.per_page,
      limit: dto.per_page,
      offset: (dto.page - 1) * dto.per_page
    }
    |> Enum.reject(fn {_k, v} -> is_nil(v) end)
    |> Map.new()
  end
end
