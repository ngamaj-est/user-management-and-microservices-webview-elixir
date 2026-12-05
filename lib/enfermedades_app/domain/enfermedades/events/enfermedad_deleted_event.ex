defmodule EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadDeletedEvent do
  @moduledoc """
  Domain event emitted when an Enfermedad is deleted.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadEvent
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @event_type "enfermedad.deleted"
  @fields [:enfermedad_id, :nombre]

  @type t :: %__MODULE__{
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: DateTime.t(),
          enfermedad_id: integer() | String.t() | nil,
          nombre: String.t() | nil
        }

  @enforce_keys [:event_id, :event_type, :occurred_at]
  defstruct [:event_id, :event_type, :occurred_at | @fields]

  @doc """
  Creates an `EnfermedadDeletedEvent` from an `%Enfermedad{}` struct, attribute collection, or ID.
  """
  @spec new(Enfermedad.t() | map() | keyword() | integer() | String.t(), keyword()) :: t()
  def new(enfermedad_or_id, opts \\ [])

  def new(enfermedad_id, opts)
      when is_integer(enfermedad_id) or (is_binary(enfermedad_id) and enfermedad_id != "") do
    EnfermedadEvent.build(__MODULE__, @event_type, %{enfermedad_id: enfermedad_id}, opts)
  end

  def new(enfermedad_or_attrs, opts) do
    EnfermedadEvent.from_enfermedad(__MODULE__, @event_type, enfermedad_or_attrs, @fields, opts)
  end
end
