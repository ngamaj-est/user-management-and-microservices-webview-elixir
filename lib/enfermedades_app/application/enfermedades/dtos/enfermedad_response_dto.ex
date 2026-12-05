defmodule EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadResponseDTO do
  @moduledoc """
  Output DTO representing a public projection of an Enfermedad entity.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @derive Jason.Encoder

  @type t :: %__MODULE__{
          id: integer() | String.t() | nil,
          nombre: String.t(),
          nombre_cientifico: String.t(),
          nivel_gravedad: NivelGravedadEnum.t(),
          nivel_gravedad_label: String.t() | nil,
          sintomas: String.t(),
          sintomas_list: [String.t()],
          medicamentos: String.t(),
          medicamentos_list: [String.t()],
          es_contagiosa: boolean(),
          es_cubierta_por_pos: boolean(),
          requiere_incapacidad: boolean(),
          created_at: DateTime.t() | NaiveDateTime.t() | nil,
          updated_at: DateTime.t() | NaiveDateTime.t() | nil
        }

  defstruct [
    :id,
    :nombre,
    :nombre_cientifico,
    :nivel_gravedad,
    :nivel_gravedad_label,
    :sintomas,
    :sintomas_list,
    :medicamentos,
    :medicamentos_list,
    :es_contagiosa,
    :es_cubierta_por_pos,
    :requiere_incapacidad,
    :created_at,
    :updated_at
  ]

  @doc """
  Maps an `%Enfermedad{}` domain entity to an `EnfermedadResponseDTO`.
  """
  @spec from_domain(Enfermedad.t()) :: t()
  def from_domain(%Enfermedad{} = enfermedad) do
    %__MODULE__{
      id: enfermedad.id,
      nombre: enfermedad.nombre,
      nombre_cientifico: enfermedad.nombre_cientifico,
      nivel_gravedad: enfermedad.nivel_gravedad,
      nivel_gravedad_label: severity_label_for(enfermedad.nivel_gravedad),
      sintomas: enfermedad.sintomas,
      sintomas_list: Enfermedad.sintomas_list(enfermedad),
      medicamentos: enfermedad.medicamentos,
      medicamentos_list: Enfermedad.medicamentos_list(enfermedad),
      es_contagiosa: enfermedad.es_contagiosa,
      es_cubierta_por_pos: enfermedad.es_cubierta_por_pos,
      requiere_incapacidad: enfermedad.requiere_incapacidad,
      created_at: enfermedad.created_at,
      updated_at: enfermedad.updated_at
    }
  end

  @doc """
  Maps a list of `%Enfermedad{}` domain entities to `EnfermedadResponseDTO` structs.
  """
  @spec from_domain_list([Enfermedad.t()]) :: [t()]
  def from_domain_list(enfermedades) when is_list(enfermedades) do
    Enum.map(enfermedades, &from_domain/1)
  end

  @doc """
  Converts the DTO into a plain map for serialization.
  """
  @spec to_map(t()) :: map()
  def to_map(%__MODULE__{} = dto), do: Map.from_struct(dto)

  defp severity_label_for(level) do
    if level in NivelGravedadEnum.values(), do: NivelGravedadEnum.label(level), else: nil
  end
end
