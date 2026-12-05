defmodule EnfermedadesApp.Application.Enfermedades.Queries.GetEnfermedadByIdQuery do
  @moduledoc """
  Application query that retrieves a single Enfermedad by unique identifier.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadResponseDTO
  alias EnfermedadesApp.Application.Enfermedades.EnfermedadSupport
  alias EnfermedadesApp.Application.Enfermedades.Mappers.EnfermedadMapper

  @doc """
  Fetches the enfermedad identified by `enfermedad_id` and maps it to `EnfermedadResponseDTO`.
  """
  @spec execute(integer() | String.t(), keyword()) ::
          {:ok, EnfermedadResponseDTO.t()} | {:error, term()}
  def execute(enfermedad_id, opts \\ []) when is_list(opts) do
    repo =
      EnfermedadSupport.resolve_adapter!(
        opts,
        :enfermedad_repository,
        :enfermedad_repository_adapter,
        :disease_repository_adapter
      )

    with {:ok, enfermedad} <- repo.get_by_id(enfermedad_id) do
      {:ok, EnfermedadMapper.to_response(enfermedad)}
    end
  end
end
