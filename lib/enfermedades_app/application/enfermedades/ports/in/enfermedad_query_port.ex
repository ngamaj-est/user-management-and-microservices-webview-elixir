defmodule EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadQueryPort do
  @moduledoc """
  Inbound (driving) application port for Enfermedad read and list queries.

  Web/API adapters depend on this port to retrieve Enfermedad projections without
  coupling to concrete query handlers or repository implementations.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO,
    ListEnfermedadesQueryDTO
  }

  @type enfermedad_id :: integer() | String.t()

  @doc """
  Retrieves a single Enfermedad by unique identifier.
  """
  @callback get_enfermedad_by_id(enfermedad_id(), keyword()) ::
              {:ok, EnfermedadResponseDTO.t()} | {:error, term()}

  @doc """
  Retrieves a single Enfermedad by unique name (`nombre`).
  """
  @callback get_enfermedad_by_nombre(String.t(), keyword()) ::
              {:ok, EnfermedadResponseDTO.t()} | {:error, term()}

  @doc """
  Retrieves a filtered and paginated list of Enfermedades.
  """
  @callback list_enfermedades(ListEnfermedadesQueryDTO.t() | map(), keyword()) ::
              {:ok, EnfermedadListResponseDTO.t()} | {:error, term()}
end
