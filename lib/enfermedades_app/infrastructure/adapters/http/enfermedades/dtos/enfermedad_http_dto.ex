defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.EnfermedadHttpDTO do
  @moduledoc """
  HTTP/OpenAPI resource representation of an Enfermedad object.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadResponseDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "Enfermedad",
    description: "Public representation of an enfermedad resource.",
    type: :object,
    required: [
      :id,
      :nombre,
      :nombre_cientifico,
      :nivel_gravedad,
      :sintomas,
      :medicamentos,
      :es_contagiosa,
      :es_cubierta_por_pos,
      :requiere_incapacidad
    ],
    properties: %{
      id: %Schema{type: :integer, example: 1},
      nombre: %Schema{type: :string, example: "Gripe común"},
      nombre_cientifico: %Schema{type: :string, example: "Influenza"},
      nivel_gravedad: %Schema{
        type: :string,
        enum: ["leve", "moderada", "grave", "critica"],
        example: "leve"
      },
      nivel_gravedad_label: %Schema{
        type: :string,
        enum: ["Leve", "Moderada", "Grave", "Critica"],
        example: "Leve",
        nullable: true
      },
      sintomas: %Schema{type: :string, example: "Fiebre, tos, congestión nasal"},
      sintomas_list: %Schema{
        type: :array,
        items: %Schema{type: :string},
        example: ["Fiebre", "tos", "congestión nasal"]
      },
      medicamentos: %Schema{type: :string, example: "Paracetamol, Loratadina"},
      medicamentos_list: %Schema{
        type: :array,
        items: %Schema{type: :string},
        example: ["Paracetamol", "Loratadina"]
      },
      es_contagiosa: %Schema{type: :boolean, example: true},
      es_cubierta_por_pos: %Schema{type: :boolean, example: true},
      requiere_incapacidad: %Schema{type: :boolean, example: false},
      created_at: %Schema{type: :string, format: :"date-time", nullable: true},
      updated_at: %Schema{type: :string, format: :"date-time", nullable: true}
    }
  })

  @doc """
  Maps an Application `EnfermedadResponseDTO` into an `EnfermedadHttpDTO`.
  """
  @spec from_application(EnfermedadResponseDTO.t()) :: t()
  def from_application(%EnfermedadResponseDTO{} = dto) do
    %__MODULE__{
      id: dto.id,
      nombre: dto.nombre,
      nombre_cientifico: dto.nombre_cientifico,
      nivel_gravedad: dto.nivel_gravedad,
      nivel_gravedad_label: dto.nivel_gravedad_label,
      sintomas: dto.sintomas,
      sintomas_list: dto.sintomas_list,
      medicamentos: dto.medicamentos,
      medicamentos_list: dto.medicamentos_list,
      es_contagiosa: dto.es_contagiosa,
      es_cubierta_por_pos: dto.es_cubierta_por_pos,
      requiere_incapacidad: dto.requiere_incapacidad,
      created_at: dto.created_at,
      updated_at: dto.updated_at
    }
  end
end
