defmodule EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadCommandPort do
  @moduledoc """
  Inbound (driving) application port for Enfermedad write commands.

  Web/API adapters (Phoenix controllers, LiveViews) depend on this port to
  trigger state-changing Enfermedad operations without coupling to command handlers.
  """

  @type enfermedad_id :: integer() | String.t()
  @type command_input :: struct() | map()
  @type command_output :: struct() | map()

  @doc """
  Creates a new Enfermedad record.
  """
  @callback create_enfermedad(command_input(), keyword()) ::
              {:ok, command_output()} | {:error, term()}

  @doc """
  Updates an existing Enfermedad record.
  """
  @callback update_enfermedad(enfermedad_id(), command_input(), keyword()) ::
              {:ok, command_output()} | {:error, term()}

  @doc """
  Deletes an Enfermedad record by identifier.
  """
  @callback delete_enfermedad(enfermedad_id(), keyword()) :: :ok | {:error, term()}
end
