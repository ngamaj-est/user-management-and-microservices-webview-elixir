defmodule EnfermedadesApp.Application.Enfermedades.DTOs.CreateEnfermedadDTO do
  @moduledoc """
  Input DTO carrying attributes to create a new Enfermedad.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadDTO

  @fields [
    :nombre,
    :nombre_cientifico,
    :nivel_gravedad,
    :sintomas,
    :medicamentos,
    :es_contagiosa,
    :es_cubierta_por_pos,
    :requiere_incapacidad
  ]

  @type t :: %__MODULE__{
          nombre: String.t() | nil,
          nombre_cientifico: String.t() | nil,
          nivel_gravedad: atom() | String.t() | nil,
          sintomas: String.t() | [String.t()] | nil,
          medicamentos: String.t() | [String.t()] | nil,
          es_contagiosa: boolean() | nil,
          es_cubierta_por_pos: boolean() | nil,
          requiere_incapacidad: boolean() | nil
        }

  defstruct @fields

  @doc """
  Builds a `CreateEnfermedadDTO` from an atom-keyed or string-keyed parameter map.
  """
  @spec from_params(map() | term()) :: t()
  def from_params(params) when is_map(params) do
    {_present, attrs} = EnfermedadDTO.extract_params(params, @fields)
    struct(__MODULE__, attrs)
  end

  def from_params(_params), do: %__MODULE__{}
end
