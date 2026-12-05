defmodule EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadCreatedEvent do
  @moduledoc """
  Domain event emitted when a new Enfermedad is created.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum
  alias EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadEvent
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @event_type "enfermedad.created"
  @fields [
    :enfermedad_id,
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
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: DateTime.t(),
          enfermedad_id: integer() | String.t() | nil,
          nombre: String.t() | nil,
          nombre_cientifico: String.t() | nil,
          nivel_gravedad: NivelGravedadEnum.t() | nil,
          sintomas: String.t() | nil,
          medicamentos: String.t() | nil,
          es_contagiosa: boolean() | nil,
          es_cubierta_por_pos: boolean() | nil,
          requiere_incapacidad: boolean() | nil
        }

  @enforce_keys [:event_id, :event_type, :occurred_at]
  defstruct [:event_id, :event_type, :occurred_at | @fields]

  @doc """
  Creates an `EnfermedadCreatedEvent` from an `%Enfermedad{}` struct or attribute collection.
  """
  @spec new(Enfermedad.t() | map() | keyword(), keyword()) :: t()
  def new(enfermedad_or_attrs, opts \\ []) do
    EnfermedadEvent.from_enfermedad(__MODULE__, @event_type, enfermedad_or_attrs, @fields, opts)
  end
end
