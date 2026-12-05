defmodule EnfermedadesApp.Application.Enfermedades.Services.EnfermedadApplicationService do
  @moduledoc """
  Application service facade for the Enfermedades module.

  Implements the inbound ports (`EnfermedadCommandPort` and
  `EnfermedadQueryPort`) and delegates execution to CQRS command and query handlers.
  """

  @behaviour EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadCommandPort
  @behaviour EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadQueryPort

  alias EnfermedadesApp.Application.Enfermedades.Commands.{
    CreateEnfermedadCommand,
    DeleteEnfermedadCommand,
    UpdateEnfermedadCommand
  }

  alias EnfermedadesApp.Application.Enfermedades.DTOs.ListEnfermedadesQueryDTO

  alias EnfermedadesApp.Application.Enfermedades.Queries.{
    GetEnfermedadByIdQuery,
    GetEnfermedadByNombreQuery,
    ListEnfermedadesQuery
  }

  @impl EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadCommandPort
  def create_enfermedad(dto_or_params, opts \\ []) do
    CreateEnfermedadCommand.execute(dto_or_params, opts)
  end

  @impl EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadCommandPort
  def update_enfermedad(enfermedad_id, dto_or_params, opts \\ []) do
    UpdateEnfermedadCommand.execute(enfermedad_id, dto_or_params, opts)
  end

  @impl EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadCommandPort
  def delete_enfermedad(enfermedad_id, opts \\ []) do
    DeleteEnfermedadCommand.execute(enfermedad_id, opts)
  end

  @impl EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadQueryPort
  def get_enfermedad_by_id(enfermedad_id, opts \\ []) do
    GetEnfermedadByIdQuery.execute(enfermedad_id, opts)
  end

  @impl EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadQueryPort
  def get_enfermedad_by_nombre(nombre, opts \\ []) do
    GetEnfermedadByNombreQuery.execute(nombre, opts)
  end

  @impl EnfermedadesApp.Application.Enfermedades.Ports.In.EnfermedadQueryPort
  def list_enfermedades(dto_or_params \\ %ListEnfermedadesQueryDTO{}, opts \\ []) do
    ListEnfermedadesQuery.execute(dto_or_params, opts)
  end
end
