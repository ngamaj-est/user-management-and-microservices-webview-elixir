defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.UpdateEnfermedadRequestDTO do
  @moduledoc """
  HTTP/OpenAPI request DTO for updating an existing Enfermedad.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Enfermedades.DTOs.UpdateEnfermedadDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "UpdateEnfermedadRequest",
    description: "Partial or full payload for updating an existing enfermedad.",
    type: :object,
    properties: %{
      nombre: %Schema{type: :string, minLength: 2, maxLength: 100, example: "Gripe estacional"},
      nombre_cientifico: %Schema{
        type: :string,
        minLength: 2,
        maxLength: 100,
        example: "Influenza A"
      },
      nivel_gravedad: %Schema{
        type: :string,
        enum: ["Leve", "Moderada", "Grave", "Critica", "leve", "moderada", "grave", "critica"],
        example: "Moderada"
      },
      sintomas: %Schema{
        oneOf: [
          %Schema{type: :string, minLength: 3, maxLength: 500},
          %Schema{type: :array, items: %Schema{type: :string}}
        ],
        example: "Fiebre alta, tos seca"
      },
      medicamentos: %Schema{
        oneOf: [
          %Schema{type: :string, minLength: 2, maxLength: 200},
          %Schema{type: :array, items: %Schema{type: :string}}
        ],
        example: "Paracetamol, Oseltamivir"
      },
      es_contagiosa: %Schema{type: :boolean, example: true},
      es_cubierta_por_pos: %Schema{type: :boolean, example: true},
      requiere_incapacidad: %Schema{type: :boolean, example: true}
    }
  })

  @doc """
  Maps this HTTP request DTO or raw params map to an Application `UpdateEnfermedadDTO`.

  When given a struct, `nil` fields are omitted so partial updates leave
  unspecified attributes unchanged. When given raw params, explicit `nil`
  values are preserved for domain validation.
  """
  @spec to_application_dto(t() | map()) :: UpdateEnfermedadDTO.t()
  def to_application_dto(%__MODULE__{} = dto) do
    dto
    |> Map.from_struct()
    |> Enum.reject(fn {_key, value} -> is_nil(value) end)
    |> Map.new()
    |> UpdateEnfermedadDTO.from_params()
  end

  def to_application_dto(params), do: UpdateEnfermedadDTO.from_params(params)
end
