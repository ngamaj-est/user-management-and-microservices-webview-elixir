defmodule EnfermedadesApp.Application.Enfermedades.Ports.Out.EnfermedadEventPublisherPort do
  @moduledoc """
  Outbound application port for publishing Enfermedad domain events.

  Infrastructure adapters (e.g. `Phoenix.PubSub` for LiveView updates, message
  brokers, or in-memory test publishers) implement this behaviour to distribute
  domain events emitted by Enfermedad use cases.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadEvent

  @doc """
  Publishes a single Enfermedad domain event.
  """
  @callback publish(event :: EnfermedadEvent.t()) :: :ok | {:error, term()}

  @doc """
  Publishes a list of Enfermedad domain events in order.
  """
  @callback publish_all(events :: [EnfermedadEvent.t()]) :: :ok | {:error, term()}
end
