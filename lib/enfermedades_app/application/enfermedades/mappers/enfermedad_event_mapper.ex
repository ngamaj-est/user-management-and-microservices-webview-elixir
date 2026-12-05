defmodule EnfermedadesApp.Application.Enfermedades.Mappers.EnfermedadEventMapper do
  @moduledoc """
  Mapper that builds Enfermedad domain events from `Enfermedad` entities and
  serializes them for outbound event publishers and microservice adapters.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Events.{
    EnfermedadCreatedEvent,
    EnfermedadDeletedEvent,
    EnfermedadEvent,
    EnfermedadUpdatedEvent
  }

  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @doc """
  Builds an `EnfermedadCreatedEvent` from an `Enfermedad` entity or attribute map.
  """
  @spec to_created_event(Enfermedad.t() | map() | keyword(), keyword()) ::
          EnfermedadCreatedEvent.t()
  def to_created_event(enfermedad_or_attrs, opts \\ []) do
    EnfermedadCreatedEvent.new(enfermedad_or_attrs, opts)
  end

  @doc """
  Builds an `EnfermedadUpdatedEvent` from an `Enfermedad` entity or attribute map.
  """
  @spec to_updated_event(Enfermedad.t() | map() | keyword(), keyword()) ::
          EnfermedadUpdatedEvent.t()
  def to_updated_event(enfermedad_or_attrs, opts \\ []) do
    EnfermedadUpdatedEvent.new(enfermedad_or_attrs, opts)
  end

  @doc """
  Builds an `EnfermedadDeletedEvent` from an `Enfermedad` entity, attribute map, or ID.
  """
  @spec to_deleted_event(
          Enfermedad.t() | map() | keyword() | integer() | String.t(),
          keyword()
        ) :: EnfermedadDeletedEvent.t()
  def to_deleted_event(enfermedad_or_id, opts \\ []) do
    EnfermedadDeletedEvent.new(enfermedad_or_id, opts)
  end

  @doc """
  Serializes an Enfermedad domain event struct into a plain event envelope map.
  """
  @spec to_map(EnfermedadEvent.t()) :: %{
          event_id: String.t(),
          event_type: String.t(),
          aggregate_type: String.t(),
          aggregate_id: integer() | String.t() | nil,
          occurred_at: DateTime.t(),
          payload: map()
        }
  def to_map(event) when is_struct(event), do: EnfermedadEvent.to_map(event)
end
