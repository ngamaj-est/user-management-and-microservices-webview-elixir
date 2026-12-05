defmodule EnfermedadesApp.Application.Enfermedades.Commands.UpdateEnfermedadCommand do
  @moduledoc """
  Application command that applies partial updates to an existing Enfermedad and
  publishes `EnfermedadUpdatedEvent`.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    EnfermedadResponseDTO,
    UpdateEnfermedadDTO
  }

  alias EnfermedadesApp.Application.Enfermedades.EnfermedadSupport
  alias EnfermedadesApp.Application.Enfermedades.Mappers.{EnfermedadEventMapper, EnfermedadMapper}
  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadAlreadyExistsException
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @doc """
  Executes enfermedad update for `enfermedad_id` using an `UpdateEnfermedadDTO` or map.
  """
  @spec execute(integer() | String.t(), UpdateEnfermedadDTO.t() | map(), keyword()) ::
          {:ok, EnfermedadResponseDTO.t()} | {:error, term()}
  def execute(enfermedad_id, dto_or_params, opts \\ [])

  def execute(enfermedad_id, %UpdateEnfermedadDTO{} = dto, opts) when is_list(opts) do
    repo =
      EnfermedadSupport.resolve_adapter!(
        opts,
        :enfermedad_repository,
        :enfermedad_repository_adapter,
        :disease_repository_adapter
      )

    domain_attrs = EnfermedadMapper.to_update_attrs(dto)

    with {:ok, existing} <- repo.get_by_id(enfermedad_id),
         {:ok, domain_attrs} <- validate_unique_nombre_change(repo, existing, domain_attrs),
         {:ok, updated} <- Enfermedad.update(existing, domain_attrs),
         {:ok, saved} <- repo.update(updated),
         :ok <-
           EnfermedadSupport.publish_event(
             EnfermedadEventMapper.to_updated_event(saved, previous_enfermedad: existing),
             opts
           ) do
      {:ok, EnfermedadMapper.to_response(saved)}
    end
  end

  def execute(enfermedad_id, params, opts) when is_map(params) and is_list(opts) do
    execute(enfermedad_id, EnfermedadMapper.to_update_dto(params), opts)
  end

  defp validate_unique_nombre_change(repo, existing, %{nombre: raw_nombre} = attrs) do
    with {:ok, normalized} <- EnfermedadSupport.validate_nombre(raw_nombre) do
      if normalized != existing.nombre and repo.exists_by_nombre?(normalized) do
        {:error, EnfermedadAlreadyExistsException.exception(nombre: normalized)}
      else
        {:ok, Map.put(attrs, :nombre, normalized)}
      end
    end
  end

  defp validate_unique_nombre_change(_repo, _existing, attrs), do: {:ok, attrs}
end
