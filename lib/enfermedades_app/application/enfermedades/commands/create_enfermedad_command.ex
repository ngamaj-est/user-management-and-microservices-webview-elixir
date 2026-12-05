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
  alias EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadCreatedEvent
  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadAlreadyExistsException
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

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
         {:ok, enfermedad} <- build_enfermedad(dto, normalized_nombre),
         {:ok, saved} <- repo.create(enfermedad),
         :ok <- EnfermedadSupport.publish_event(EnfermedadCreatedEvent.new(saved), opts) do
      {:ok, EnfermedadResponseDTO.from_domain(saved)}
    end
  end

  def execute(params, opts) when is_map(params) and is_list(opts) do
    params
    |> CreateEnfermedadDTO.from_params()
    |> execute(opts)
  end

  defp ensure_nombre_available(repo, nombre) do
    if repo.exists_by_nombre?(nombre) do
      {:error, EnfermedadAlreadyExistsException.exception(nombre: nombre)}
    else
      :ok
    end
  end

  defp build_enfermedad(dto, nombre) do
    Enfermedad.create(%{
      nombre: nombre,
      nombre_cientifico: dto.nombre_cientifico,
      nivel_gravedad: dto.nivel_gravedad,
      sintomas: dto.sintomas,
      medicamentos: dto.medicamentos,
      es_contagiosa: dto.es_contagiosa,
      es_cubierta_por_pos: dto.es_cubierta_por_pos,
      requiere_incapacidad: dto.requiere_incapacidad
    })
  end
end
