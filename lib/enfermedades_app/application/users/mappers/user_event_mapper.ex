defmodule EnfermedadesApp.Application.Users.Mappers.UserEventMapper do
  @moduledoc """
  Mapper that builds User domain events from `User` entities and serializes
  them for outbound event publishers and microservice adapters.
  """

  alias EnfermedadesApp.Domain.Users.Events.{
    UserActivatedEvent,
    UserCreatedEvent,
    UserDeactivatedEvent,
    UserDeletedEvent,
    UserEvent,
    UserPasswordChangedEvent,
    UserUpdatedEvent
  }

  alias EnfermedadesApp.Domain.Users.Models.User

  @doc """
  Builds a `UserCreatedEvent` from a `User` entity or attribute map.
  """
  @spec to_created_event(User.t() | map() | keyword(), keyword()) :: UserCreatedEvent.t()
  def to_created_event(user_or_attrs, opts \\ []), do: UserCreatedEvent.new(user_or_attrs, opts)

  @doc """
  Builds a `UserUpdatedEvent` from a `User` entity or attribute map.
  """
  @spec to_updated_event(User.t() | map() | keyword(), keyword()) :: UserUpdatedEvent.t()
  def to_updated_event(user_or_attrs, opts \\ []), do: UserUpdatedEvent.new(user_or_attrs, opts)

  @doc """
  Builds a `UserDeletedEvent` from a `User` entity, attribute map, or user ID.
  """
  @spec to_deleted_event(User.t() | map() | keyword() | integer() | String.t(), keyword()) ::
          UserDeletedEvent.t()
  def to_deleted_event(user_or_id, opts \\ []), do: UserDeletedEvent.new(user_or_id, opts)

  @doc """
  Builds a `UserPasswordChangedEvent` from a `User` entity or attribute map.
  """
  @spec to_password_changed_event(User.t() | map() | keyword(), keyword()) ::
          UserPasswordChangedEvent.t()
  def to_password_changed_event(user_or_attrs, opts \\ []) do
    UserPasswordChangedEvent.new(user_or_attrs, opts)
  end

  @doc """
  Builds a `UserActivatedEvent` from a `User` entity or attribute map.
  """
  @spec to_activated_event(User.t() | map() | keyword(), keyword()) :: UserActivatedEvent.t()
  def to_activated_event(user_or_attrs, opts \\ []) do
    UserActivatedEvent.new(user_or_attrs, opts)
  end

  @doc """
  Builds a `UserDeactivatedEvent` from a `User` entity or attribute map.
  """
  @spec to_deactivated_event(User.t() | map() | keyword(), keyword()) :: UserDeactivatedEvent.t()
  def to_deactivated_event(user_or_attrs, opts \\ []) do
    UserDeactivatedEvent.new(user_or_attrs, opts)
  end

  @doc """
  Serializes a User domain event struct into a plain event envelope map.
  """
  @spec to_map(UserEvent.t()) :: %{
          event_id: String.t(),
          event_type: String.t(),
          aggregate_type: String.t(),
          aggregate_id: integer() | String.t() | nil,
          occurred_at: DateTime.t(),
          payload: map()
        }
  def to_map(event) when is_struct(event), do: UserEvent.to_map(event)
end
