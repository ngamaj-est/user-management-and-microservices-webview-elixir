defmodule EnfermedadesApp.Application.Enfermedades.EnfermedadSupport do
  @moduledoc """
  Shared helper functions for Enfermedades application commands and queries.

  Resolves outbound adapters from runtime options or application configuration,
  validates disease names, and dispatches domain events.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.InvalidEnfermedadDataException
  alias EnfermedadesApp.Domain.Enfermedades.ValueObjects.NombreEnfermedad

  @doc """
  Resolves a required outbound adapter module from `opts` or application config.
  """
  @spec resolve_adapter!(keyword(), atom(), atom(), atom() | nil) :: module()
  def resolve_adapter!(opts, opt_key, config_key, fallback_config_key \\ nil)
      when is_list(opts) and is_atom(opt_key) and is_atom(config_key) do
    case resolve_optional_adapter(opts, opt_key, config_key, fallback_config_key) do
      nil ->
        raise ArgumentError,
              "Missing adapter for #{inspect(opt_key)} / #{inspect(config_key)}"

      adapter ->
        adapter
    end
  end

  @doc """
  Resolves an optional outbound adapter module from `opts` or application config.
  """
  @spec resolve_optional_adapter(keyword(), atom(), atom(), atom() | nil) :: module() | nil
  def resolve_optional_adapter(opts, opt_key, config_key, fallback_config_key \\ nil)
      when is_list(opts) and is_atom(opt_key) and is_atom(config_key) do
    with :error <- Keyword.fetch(opts, opt_key),
         :error <- Keyword.fetch(opts, config_key) do
      Application.get_env(:enfermedades_app, config_key) ||
        if(fallback_config_key, do: Application.get_env(:enfermedades_app, fallback_config_key))
    else
      {:ok, adapter} -> adapter
    end
  end

  @doc """
  Validates and normalizes a disease name (`nombre`).
  """
  @spec validate_nombre(term()) :: {:ok, String.t()} | {:error, %InvalidEnfermedadDataException{}}
  def validate_nombre(raw_nombre) do
    case NombreEnfermedad.new(raw_nombre) do
      {:ok, %NombreEnfermedad{value: normalized}} -> {:ok, normalized}
      {:error, reason} -> {:error, InvalidEnfermedadDataException.from_reason(reason)}
    end
  end

  @doc """
  Publishes an Enfermedad domain event if an event publisher adapter is configured or supplied.
  """
  @spec publish_event(struct(), keyword()) :: :ok | {:error, term()}
  def publish_event(event, opts) when is_struct(event) and is_list(opts) do
    case resolve_optional_adapter(opts, :event_publisher, :enfermedad_event_publisher_adapter) do
      nil -> :ok
      publisher -> publisher.publish(event)
    end
  end
end
