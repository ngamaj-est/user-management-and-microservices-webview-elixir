defmodule EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadCommandPort do
  @moduledoc """
  Inbound (driving) application port for Enfermedad write commands.

  Web/API adapters (Phoenix controllers, LiveViews) depend on this port to
  trigger state-changing Enfermedad operations without coupling to command handlers.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    CreateEnfermedadDTO,
    EnfermedadResponseDTO,
    UpdateEnfermedadDTO
  }

  @type enfermedad_id :: integer() | String.t()

  @doc """
  Creates a new Enfermedad record.
  """
  @callback create_enfermedad(CreateEnfermedadDTO.t() | map(), keyword()) ::
              {:ok, EnfermedadResponseDTO.t()} | {:error, term()}

  @doc """
  Updates an existing Enfermedad record.
  """
  @callback update_enfermedad(enfermedad_id(), UpdateEnfermedadDTO.t() | map(), keyword()) ::
              {:ok, EnfermedadResponseDTO.t()} | {:error, term()}

  @doc """
  Deletes an Enfermedad record by identifier.
  """
  @callback delete_enfermedad(enfermedad_id(), keyword()) :: :ok | {:error, term()}
end
