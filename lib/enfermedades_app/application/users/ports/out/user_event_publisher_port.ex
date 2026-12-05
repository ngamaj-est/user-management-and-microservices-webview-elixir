defmodule EnfermedadesApp.Application.Users.Ports.Out.UserEventPublisherPort do
  @moduledoc """
  Outbound application port for publishing User domain events.

  Infrastructure adapters (e.g. `Phoenix.PubSub` for LiveView updates, message
  brokers, or in-memory test publishers) implement this behaviour to distribute
  domain events emitted by User use cases.
  """

  alias EnfermedadesApp.Domain.Users.Events.UserEvent

  @doc """
  Publishes a single User domain event.
  """
  @callback publish(event :: UserEvent.t()) :: :ok | {:error, term()}

  @doc """
  Publishes a list of User domain events in order.
  """
  @callback publish_all(events :: [UserEvent.t()]) :: :ok | {:error, term()}
end
