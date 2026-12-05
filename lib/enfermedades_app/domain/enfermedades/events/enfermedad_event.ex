defmodule EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadEvent do
  @moduledoc """
  Shared helpers for building, identifying, and serializing Enfermedad domain events.

  Every Enfermedad domain event is immutable and carries `:event_id`,
  `:event_type`, and `:occurred_at` metadata alongside aggregate attributes.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @type t :: struct()

  @event_namespace "Elixir.EnfermedadesApp.Domain.Enfermedades.Events."
  @metadata_fields [:event_id, :event_type, :occurred_at, :enfermedad_id]

  @doc """
  Builds a domain event struct for `module` from an `%Enfermedad{}` struct or
  attribute collection.
  """
  @spec from_enfermedad(
          module(),
          String.t(),
          Enfermedad.t() | map() | keyword(),
          [atom()],
          keyword(),
          map()
        ) :: t()
  def from_enfermedad(
        module,
        event_type,
        enfermedad_or_attrs,
        fields,
        opts \\ [],
        extra_attrs \\ %{}
      )
      when is_atom(module) and is_binary(event_type) and is_list(fields) and is_list(opts) and
             is_map(extra_attrs) do
    attrs =
      enfermedad_or_attrs
      |> extract_enfermedad_attrs(fields)
      |> Map.merge(extra_attrs)

    build(module, event_type, attrs, opts)
  end

  @doc """
  Builds an event struct for `module` with standardized event metadata.
  """
  @spec build(module(), String.t(), map() | keyword(), keyword()) :: t()
  def build(module, event_type, attrs, opts \\ [])
      when is_atom(module) and is_binary(event_type) and (is_map(attrs) or is_list(attrs)) and
             is_list(opts) do
    attrs_map = if is_map(attrs), do: attrs, else: Map.new(attrs)
    {event_id, occurred_at} = resolve_metadata(opts)

    event_attrs =
      attrs_map
      |> Map.put(:event_id, event_id)
      |> Map.put(:event_type, event_type)
      |> Map.put(:occurred_at, occurred_at)

    struct!(module, event_attrs)
  end

  @doc """
  Extracts aggregate attributes from an `%Enfermedad{}` struct or attribute map/keyword list.
  """
  @spec extract_enfermedad_attrs(Enfermedad.t() | map() | keyword(), [atom()]) :: map()
  def extract_enfermedad_attrs(%Enfermedad{} = enfermedad, keys) when is_list(keys) do
    Enum.reduce(keys, %{}, fn
      :enfermedad_id, acc -> Map.put(acc, :enfermedad_id, enfermedad.id)
      key, acc -> Map.put(acc, key, Map.get(enfermedad, key))
    end)
  end

  def extract_enfermedad_attrs(attrs, keys) when is_map(attrs) and is_list(keys) do
    Enum.reduce(keys, %{}, fn
      :enfermedad_id, acc ->
        cond do
          Map.has_key?(attrs, :enfermedad_id) ->
            Map.put(acc, :enfermedad_id, Map.get(attrs, :enfermedad_id))

          Map.has_key?(attrs, :id) ->
            Map.put(acc, :enfermedad_id, Map.get(attrs, :id))

          true ->
            acc
        end

      key, acc ->
        case Map.fetch(attrs, key) do
          {:ok, value} -> Map.put(acc, key, value)
          :error -> acc
        end
    end)
  end

  def extract_enfermedad_attrs(attrs, keys) when is_list(attrs) and is_list(keys) do
    attrs
    |> Map.new()
    |> extract_enfermedad_attrs(keys)
  end

  @doc """
  Returns `true` if `term` is a valid Enfermedad domain event struct.
  """
  @spec domain_event?(term()) :: boolean()
  def domain_event?(%{
        __struct__: module,
        event_id: id,
        event_type: type,
        occurred_at: %DateTime{}
      })
      when is_binary(id) and id != "" and is_binary(type) and type != "" do
    module
    |> Atom.to_string()
    |> String.starts_with?(@event_namespace)
  end

  def domain_event?(_), do: false

  @doc """
  Converts an Enfermedad domain event struct into a serializable event envelope map.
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
          enfermedad_id: enfermedad_id
        } = event
      )
      when is_struct(event) do
    payload =
      event
      |> Map.from_struct()
      |> Map.drop(@metadata_fields)

    %{
      event_id: event_id,
      event_type: event_type,
      aggregate_type: "enfermedad",
      aggregate_id: enfermedad_id,
      occurred_at: occurred_at,
      payload: payload
    }
  end

  defp resolve_metadata([]), do: {generate_event_id(), DateTime.utc_now()}

  defp resolve_metadata(opts) do
    event_id =
      case Keyword.get(opts, :event_id) do
        id when is_binary(id) and id != "" -> id
        _ -> generate_event_id()
      end

    occurred_at =
      case Keyword.get(opts, :occurred_at) do
        %DateTime{} = dt -> dt
        _ -> DateTime.utc_now()
      end

    {event_id, occurred_at}
  end

  defp generate_event_id do
    <<u0::48, _::4, u1::12, _::2, u2::62>> = :crypto.strong_rand_bytes(16)

    <<a::binary-size(8), b::binary-size(4), c::binary-size(4), d::binary-size(4),
      e::binary-size(12)>> =
      Base.encode16(<<u0::48, 4::4, u1::12, 2::2, u2::62>>, case: :lower)

    <<a::binary, "-", b::binary, "-", c::binary, "-", d::binary, "-", e::binary>>
  end
end
