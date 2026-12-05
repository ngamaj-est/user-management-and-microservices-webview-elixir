defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.CreateEnfermedadRequestDTO do
  @moduledoc """
  HTTP/OpenAPI request DTO for creating a new Enfermedad.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Enfermedades.DTOs.CreateEnfermedadDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "CreateEnfermedadRequest",
    description: "Payload required to register a new enfermedad.",
    type: :object,
    required: [:nombre, :nombre_cientifico, :nivel_gravedad, :sintomas, :medicamentos],
    properties: %{
      nombre: %Schema{type: :string, minLength: 2, maxLength: 100, example: "Gripe común"},
      nombre_cientifico: %Schema{
        type: :string,
        minLength: 2,
        maxLength: 100,
        example: "Influenza"
      },
      nivel_gravedad: %Schema{
        type: :string,
        enum: ["Leve", "Moderada", "Grave", "Critica", "leve", "moderada", "grave", "critica"],
        example: "Leve"
      },
      sintomas: %Schema{
        oneOf: [
          %Schema{type: :string, minLength: 3, maxLength: 500},
          %Schema{type: :array, items: %Schema{type: :string}}
        ],
        example: "Fiebre, tos, congestión nasal"
      },
      medicamentos: %Schema{
        oneOf: [
          %Schema{type: :string, minLength: 2, maxLength: 200},
          %Schema{type: :array, items: %Schema{type: :string}}
        ],
        example: "Paracetamol, Loratadina"
      },
      es_contagiosa: %Schema{type: :boolean, default: false, example: true},
      es_cubierta_por_pos: %Schema{type: :boolean, default: false, example: true},
      requiere_incapacidad: %Schema{type: :boolean, default: false, example: false}
    }
  })

  @doc """
  Maps this HTTP request DTO or raw params map to an Application `CreateEnfermedadDTO`.
  """
  @spec to_application_dto(t() | map()) :: CreateEnfermedadDTO.t()
  def to_application_dto(%__MODULE__{} = dto) do
    dto
    |> Map.from_struct()
    |> CreateEnfermedadDTO.from_params()
  end

  def to_application_dto(params), do: CreateEnfermedadDTO.from_params(params)
end
