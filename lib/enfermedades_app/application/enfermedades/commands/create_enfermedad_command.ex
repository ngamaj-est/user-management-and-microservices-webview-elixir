defmodule EnfermedadesApp.Application.Enfermedades.Commands.CreateEnfermedadCommand do
  @moduledoc """
  Application command that validates, persists a new Enfermedad, and publishes
  `EnfermedadCreatedEvent`.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    CreateEnfermedadDTO,
    EnfermedadResponseDTO
  }

  alias EnfermedadesApp.Application.Enfermedades.EnfermedadSupport
  alias EnfermedadesApp.Application.Enfermedades.Mappers.{EnfermedadEventMapper, EnfermedadMapper}
  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadAlreadyExistsException

  @doc """
  Executes enfermedad creation from a `CreateEnfermedadDTO` or parameter map.
  """
  @spec execute(CreateEnfermedadDTO.t() | map(), keyword()) ::
          {:ok, EnfermedadResponseDTO.t()} | {:error, term()}
  def execute(dto_or_params, opts \\ [])

  def execute(%CreateEnfermedadDTO{} = dto, opts) when is_list(opts) do
    repo =
      EnfermedadSupport.resolve_adapter!(
        opts,
        :enfermedad_repository,
        :enfermedad_repository_adapter,
        :disease_repository_adapter
      )

    with {:ok, normalized_nombre} <- EnfermedadSupport.validate_nombre(dto.nombre),
         :ok <- ensure_nombre_available(repo, normalized_nombre),
         {:ok, enfermedad} <- EnfermedadMapper.to_domain(dto, %{nombre: normalized_nombre}),
         {:ok, saved} <- repo.create(enfermedad),
         :ok <-
           EnfermedadSupport.publish_event(EnfermedadEventMapper.to_created_event(saved), opts) do
      {:ok, EnfermedadMapper.to_response(saved)}
    end
  end

  def execute(params, opts) when is_map(params) and is_list(opts) do
    params
    |> EnfermedadMapper.to_create_dto()
    |> execute(opts)
  end

  defp ensure_nombre_available(repo, nombre) do
    if repo.exists_by_nombre?(nombre) do
      {:error, EnfermedadAlreadyExistsException.exception(nombre: nombre)}
    else
      :ok
    end
  end
end
