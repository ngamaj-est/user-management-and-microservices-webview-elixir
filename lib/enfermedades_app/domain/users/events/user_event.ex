defmodule EnfermedadesApp.Domain.Users.Events.UserEvent do
  @moduledoc """
  Shared helpers for building, identifying, and serializing User domain events.

  Every User domain event is immutable and carries `:event_id`, `:event_type`,
  and `:occurred_at` metadata alongside non-sensitive aggregate attributes.
  """

  alias EnfermedadesApp.Domain.Users.Models.User

  @type t :: %{
          __struct__: module(),
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: DateTime.t(),
          user_id: integer() | String.t() | nil
        }

  @event_namespace "Elixir.EnfermedadesApp.Domain.Users.Events."
  @metadata_fields [:event_id, :event_type, :occurred_at, :user_id]

  @doc """
  Builds an event struct for `module` with standardized event metadata.
  """
  @spec build(module(), String.t(), map() | keyword(), keyword()) :: t()
  def build(module, event_type, attrs, opts \\ [])
      when is_atom(module) and is_binary(event_type) and (is_map(attrs) or is_list(attrs)) and
             is_list(opts) do
    attrs_map = Map.new(attrs)
    opts_map = Map.new(opts)

    metadata = %{
      event_id: Map.get(opts_map, :event_id) || generate_event_id(),
      event_type: event_type,
      occurred_at: Map.get(opts_map, :occurred_at) || DateTime.utc_now()
    }

    struct!(module, Map.merge(attrs_map, metadata))
  end

  @doc """
  Extracts non-sensitive attributes from a `%User{}` struct or attribute map/keyword list.
  """
  @spec extract_user_attrs(User.t() | map() | keyword(), [atom()]) :: map()
  def extract_user_attrs(%User{} = user, keys) when is_list(keys) do
    source = %{
      user_id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      status: user.status
    }

    Map.take(source, keys)
  end

  def extract_user_attrs(attrs, keys) when is_map(attrs) or is_list(attrs) do
    attrs_map = Map.new(attrs)

    attrs_map =
      if not Map.has_key?(attrs_map, :user_id) and Map.has_key?(attrs_map, :id) do
        Map.put(attrs_map, :user_id, attrs_map.id)
      else
        attrs_map
      end

    Map.take(attrs_map, keys)
  end

  @doc """
  Returns `true` if `term` is a User domain event struct.
  """
  @spec domain_event?(term()) :: boolean()
  def domain_event?(%{
        __struct__: module,
        event_id: id,
        event_type: type,
        occurred_at: %DateTime{}
      })
      when is_binary(id) and is_binary(type) do
    module
    |> Atom.to_string()
    |> String.starts_with?(@event_namespace)
  end

  def domain_event?(_), do: false

  @doc """
  Converts a User domain event struct into a serializable event envelope map.
  """
  @spec to_map(t()) :: %{
          event_id: String.t(),
          event_type: String.t(),
          aggregate_type: String.t(),
          aggregate_id: integer() | String.t() | nil,
          occurred_at: DateTime.t(),
          payload: map()
        }
  def to_map(
        %{
          event_id: event_id,
          event_type: event_type,
          occurred_at: occurred_at,
          user_id: user_id
        } = event
      ) do
    payload =
      event
      |> Map.from_struct()
      |> Map.drop(@metadata_fields)

    %{
      event_id: event_id,
      event_type: event_type,
      aggregate_type: "user",
      aggregate_id: user_id,
      occurred_at: occurred_at,
      payload: payload
    }
  end

  defp generate_event_id do
    <<u0::48, _::4, u1::12, _::2, u2::62>> = :crypto.strong_rand_bytes(16)
    uuid_bytes = <<u0::48, 4::4, u1::12, 2::2, u2::62>>
    format_uuid(uuid_bytes)
  end

  defp format_uuid(
         <<a::binary-size(4), b::binary-size(2), c::binary-size(2), d::binary-size(2),
           e::binary-size(6)>>
       ) do
    [a, b, c, d, e]
    |> Enum.map(&Base.encode16(&1, case: :lower))
    |> Enum.join("-")
  end
end
