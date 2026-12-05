defmodule EnfermedadesApp.Application.Enfermedades.Queries.GetEnfermedadByNombreQuery do
  @moduledoc """
  Application query that retrieves a single Enfermedad by unique name (`nombre`).
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadResponseDTO
  alias EnfermedadesApp.Application.Enfermedades.EnfermedadSupport
  alias EnfermedadesApp.Application.Enfermedades.Mappers.EnfermedadMapper

  @doc """
  Validates/normalizes `raw_nombre` and fetches the matching `EnfermedadResponseDTO`.
  """
  @spec execute(String.t(), keyword()) ::
          {:ok, EnfermedadResponseDTO.t()} | {:error, term()}
  def execute(raw_nombre, opts \\ []) when is_list(opts) do
    repo =
      EnfermedadSupport.resolve_adapter!(
        opts,
        :enfermedad_repository,
        :enfermedad_repository_adapter,
        :disease_repository_adapter
      )

    with {:ok, normalized_nombre} <- EnfermedadSupport.validate_nombre(raw_nombre),
         {:ok, enfermedad} <- repo.get_by_nombre(normalized_nombre) do
      {:ok, EnfermedadMapper.to_response(enfermedad)}
    end
  end
end
