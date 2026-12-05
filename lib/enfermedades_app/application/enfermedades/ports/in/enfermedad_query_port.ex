defmodule EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadQueryPort do
  @moduledoc """
  Inbound (driving) application port for Enfermedad read and list queries.

  Web/API adapters depend on this port to retrieve Enfermedad projections without
  coupling to concrete query handlers or repository implementations.
  """

  @type enfermedad_id :: integer() | String.t()
  @type query_input :: struct() | map()
  @type query_output :: struct() | map()

  @doc """
  Retrieves a single Enfermedad by unique identifier.
  """
  @callback get_enfermedad_by_id(enfermedad_id(), keyword()) ::
              {:ok, query_output()} | {:error, term()}

  @doc """
  Retrieves a single Enfermedad by unique name (`nombre`).
  """
  @callback get_enfermedad_by_nombre(String.t(), keyword()) ::
              {:ok, query_output()} | {:error, term()}

  @doc """
  Retrieves a filtered and paginated list of Enfermedades.
  """
  @callback list_enfermedades(query_input(), keyword()) ::
              {:ok, query_output()} | {:error, term()}
end
