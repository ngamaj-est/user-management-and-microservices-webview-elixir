defmodule EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadUpdatedEvent do
  @moduledoc """
  Domain event emitted when an Enfermedad's attributes are updated.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum
  alias EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadEvent
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @event_type "enfermedad.updated"
  @tracked_fields [
    :nombre,
    :nombre_cientifico,
    :nivel_gravedad,
    :sintomas,
    :medicamentos,
    :es_contagiosa,
    :es_cubierta_por_pos,
    :requiere_incapacidad
  ]
  @fields [:enfermedad_id | @tracked_fields]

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
          requiere_incapacidad: boolean() | nil,
          changed_fields: [atom()]
        }

  @enforce_keys [:event_id, :event_type, :occurred_at]
  defstruct [:event_id, :event_type, :occurred_at, changed_fields: []] ++ @fields

  @doc """
  Creates an `EnfermedadUpdatedEvent` from an `%Enfermedad{}` struct or attribute collection.

  Accepts `:changed_fields` or `:previous_enfermedad` in `opts` to record which fields changed.
  """
  @spec new(Enfermedad.t() | map() | keyword(), keyword()) :: t()
  def new(enfermedad_or_attrs, opts \\ []) do
    changed_fields = resolve_changed_fields(enfermedad_or_attrs, opts)

    EnfermedadEvent.from_enfermedad(
      __MODULE__,
      @event_type,
      enfermedad_or_attrs,
      @fields,
      opts,
      %{changed_fields: changed_fields}
    )
  end

  defp resolve_changed_fields(enfermedad_or_attrs, opts) do
    case Keyword.fetch(opts, :changed_fields) do
      {:ok, fields} when is_list(fields) ->
        fields
        |> Enum.filter(&(&1 in @tracked_fields))
        |> Enum.uniq()

      _ ->
        case Keyword.get(opts, :previous_enfermedad) do
          %Enfermedad{} = previous when is_map(enfermedad_or_attrs) ->
            diff_fields(previous, enfermedad_or_attrs)

          _ ->
            []
        end
    end
  end

  defp diff_fields(%Enfermedad{} = previous, %Enfermedad{} = current) do
    Enum.filter(@tracked_fields, fn field ->
      Map.get(previous, field) != Map.get(current, field)
    end)
  end

  defp diff_fields(%Enfermedad{} = previous, attrs) when is_map(attrs) do
    Enum.filter(@tracked_fields, fn field ->
      case Map.fetch(attrs, field) do
        {:ok, new_value} -> Map.get(previous, field) != new_value
        :error -> false
      end
    end)
  end
end
