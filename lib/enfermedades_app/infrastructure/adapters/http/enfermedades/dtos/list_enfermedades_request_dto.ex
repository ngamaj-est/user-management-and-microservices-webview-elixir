defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.ListEnfermedadesRequestDTO do
  @moduledoc """
  HTTP/OpenAPI query parameters DTO for listing and filtering Enfermedades.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Enfermedades.DTOs.ListEnfermedadesQueryDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "ListEnfermedadesRequest",
    description: "Query filters and pagination parameters for listing enfermedades.",
    type: :object,
    properties: %{
      nivel_gravedad: %Schema{
        type: :string,
        enum: ["Leve", "Moderada", "Grave", "Critica", "leve", "moderada", "grave", "critica"],
        example: "Grave"
      },
      es_contagiosa: %Schema{type: :boolean, example: true},
      es_cubierta_por_pos: %Schema{type: :boolean, example: true},
      requiere_incapacidad: %Schema{type: :boolean, example: false},
      search: %Schema{type: :string, example: "fiebre"},
      page: %Schema{type: :integer, minimum: 1, default: 1, example: 1},
      per_page: %Schema{type: :integer, minimum: 1, maximum: 100, default: 20, example: 20}
    }
  })

  @doc """
  Maps this HTTP query DTO or raw query params map to an Application `ListEnfermedadesQueryDTO`.
  """
  @spec to_application_dto(t() | map()) :: ListEnfermedadesQueryDTO.t()
  def to_application_dto(%__MODULE__{} = dto) do
    dto
    |> Map.from_struct()
    |> ListEnfermedadesQueryDTO.from_params()
  end

  def to_application_dto(params), do: ListEnfermedadesQueryDTO.from_params(params)
end
