defmodule EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort do
  @moduledoc """
  Outbound repository port for Enfermedad persistence and CRUDL operations.

  Infrastructure adapters (such as PostgreSQL/Ecto repositories or in-memory
  test doubles) implement this behaviour so the domain and application layers
  remain decoupled from storage details.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.{
    EnfermedadAlreadyExistsException,
    EnfermedadNotFoundException,
    InvalidEnfermedadDataException
  }

  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @type enfermedad_id :: integer() | String.t()
  @type list_filters :: map() | keyword()
  @type domain_error ::
          %EnfermedadNotFoundException{}
          | %EnfermedadAlreadyExistsException{}
          | %InvalidEnfermedadDataException{}
          | term()

  @doc """
  Persists a new enfermedad entity.
  """
  @callback create(%Enfermedad{}) :: {:ok, %Enfermedad{}} | {:error, domain_error()}

  @doc """
  Retrieves an enfermedad by its unique identifier.
  """
  @callback get_by_id(enfermedad_id()) ::
              {:ok, %Enfermedad{}} | {:error, %EnfermedadNotFoundException{} | term()}

  @doc """
  Retrieves an enfermedad by its unique common name (`nombre`).
  """
  @callback get_by_nombre(String.t()) ::
              {:ok, %Enfermedad{}} | {:error, %EnfermedadNotFoundException{} | term()}

  @doc """
  Lists enfermedades matching optional filter criteria (e.g. nivel_gravedad,
  es_contagiosa, es_cubierta_por_pos, requiere_incapacidad, search, pagination).
  """
  @callback list(list_filters()) :: {:ok, [%Enfermedad{}]} | {:error, term()}

  @doc """
  Persists changes to an existing enfermedad entity.
  """
  @callback update(%Enfermedad{}) :: {:ok, %Enfermedad{}} | {:error, domain_error()}

  @doc """
  Deletes an enfermedad by its unique identifier.
  """
  @callback delete(enfermedad_id()) :: :ok | {:error, %EnfermedadNotFoundException{} | term()}

  @doc """
  Checks whether an enfermedad already exists with the given `nombre`.
  """
  @callback exists_by_nombre?(String.t()) :: boolean()
end
