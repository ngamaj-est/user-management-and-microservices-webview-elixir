defmodule EnfermedadesApp.Application.Enfermedades.Commands.DeleteEnfermedadCommand do
  @moduledoc """
  Application command that deletes an existing Enfermedad and publishes
  `EnfermedadDeletedEvent`.
  """

  alias EnfermedadesApp.Application.Enfermedades.EnfermedadSupport
  alias EnfermedadesApp.Application.Enfermedades.Mappers.EnfermedadEventMapper

  @doc """
  Deletes the enfermedad identified by `enfermedad_id`.
  """
  @spec execute(integer() | String.t(), keyword()) :: :ok | {:error, term()}
  def execute(enfermedad_id, opts \\ []) when is_list(opts) do
    repo =
      EnfermedadSupport.resolve_adapter!(
        opts,
        :enfermedad_repository,
        :enfermedad_repository_adapter,
        :disease_repository_adapter
      )

    with {:ok, existing} <- repo.get_by_id(enfermedad_id),
         :ok <- repo.delete(enfermedad_id) do
      EnfermedadSupport.publish_event(EnfermedadEventMapper.to_deleted_event(existing), opts)
    end
  end
end
