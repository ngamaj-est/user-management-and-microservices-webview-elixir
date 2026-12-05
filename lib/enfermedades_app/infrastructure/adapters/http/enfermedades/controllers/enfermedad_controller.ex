defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.Controllers.EnfermedadController do
  @moduledoc """
  HTTP REST controller adapter for Enfermedades CRUDL endpoints.

  Translates HTTP requests into Application commands and queries via
  `EnfermedadHttpMapper`, delegates through `EnfermedadCommandPort` and
  `EnfermedadQueryPort`, and renders OpenAPI-documented JSON responses.
  """

  use EnfermedadesAppWeb, :controller
  use OpenApiSpex.ControllerSpecs

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO
  }

  alias EnfermedadesApp.Application.Enfermedades.Services.EnfermedadApplicationService

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.{
    CreateEnfermedadRequestDTO,
    EnfermedadErrorHttpResponseDTO,
    EnfermedadHttpResponseDTO,
    EnfermedadListHttpResponseDTO,
    UpdateEnfermedadRequestDTO
  }

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.Mappers.EnfermedadHttpMapper

  tags(["Enfermedades"])
  security([%{"bearerAuth" => []}])

  operation(:index,
    summary: "List enfermedades",
    description: "Returns a filtered and paginated list of enfermedades.",
    parameters: [
      nivel_gravedad: [
        in: :query,
        type: :string,
        description: "Filter by severity (Leve, Moderada, Grave, Critica)"
      ],
      es_contagiosa: [in: :query, type: :boolean, description: "Filter by contagious flag"],
      es_cubierta_por_pos: [
        in: :query,
        type: :boolean,
        description: "Filter by POS coverage flag"
      ],
      requiere_incapacidad: [
        in: :query,
        type: :boolean,
        description: "Filter by medical leave requirement flag"
      ],
      search: [
        in: :query,
        type: :string,
        description: "Search across nombre, nombre_cientifico, sintomas, and medicamentos"
      ],
      page: [in: :query, type: :integer, description: "Page number (default 1)"],
      per_page: [in: :query, type: :integer, description: "Page size (default 20, max 100)"]
    ],
    responses: [
      ok: {"Paginated enfermedades list", "application/json", EnfermedadListHttpResponseDTO}
    ]
  )

  def index(conn, params) do
    result =
      params
      |> EnfermedadHttpMapper.to_list_query_dto()
      |> query_port(conn).list_enfermedades(deps(conn))

    respond(conn, result, :ok)
  end

  operation(:show,
    summary: "Get enfermedad by ID",
    parameters: [
      id: [in: :path, type: :integer, required: true, description: "Enfermedad ID"]
    ],
    responses: [
      ok: {"Enfermedad details", "application/json", EnfermedadHttpResponseDTO},
      not_found: {"Enfermedad not found", "application/json", EnfermedadErrorHttpResponseDTO}
    ]
  )

  def show(conn, %{"id" => id}) do
    result = query_port(conn).get_enfermedad_by_id(id, deps(conn))
    respond(conn, result, :ok)
  end

  operation(:show_by_nombre,
    summary: "Get enfermedad by nombre",
    parameters: [
      nombre: [
        in: :path,
        type: :string,
        required: true,
        description: "Unique enfermedad common name"
      ]
    ],
    responses: [
      ok: {"Enfermedad details", "application/json", EnfermedadHttpResponseDTO},
      not_found: {"Enfermedad not found", "application/json", EnfermedadErrorHttpResponseDTO},
      unprocessable_entity:
        {"Validation error", "application/json", EnfermedadErrorHttpResponseDTO}
    ]
  )

  def show_by_nombre(conn, %{"nombre" => nombre}) do
    result = query_port(conn).get_enfermedad_by_nombre(nombre, deps(conn))
    respond(conn, result, :ok)
  end

  operation(:create,
    summary: "Create enfermedad",
    request_body: {"Enfermedad creation payload", "application/json", CreateEnfermedadRequestDTO},
    responses: [
      created: {"Created enfermedad", "application/json", EnfermedadHttpResponseDTO},
      conflict: {"Enfermedad already exists", "application/json", EnfermedadErrorHttpResponseDTO},
      unprocessable_entity:
        {"Validation error", "application/json", EnfermedadErrorHttpResponseDTO}
    ]
  )

  def create(conn, params) do
    result =
      params
      |> EnfermedadHttpMapper.to_create_dto()
      |> command_port(conn).create_enfermedad(deps(conn))

    respond(conn, result, :created)
  end

  operation(:update,
    summary: "Update enfermedad",
    parameters: [
      id: [in: :path, type: :integer, required: true, description: "Enfermedad ID"]
    ],
    request_body: {"Enfermedad update payload", "application/json", UpdateEnfermedadRequestDTO},
    responses: [
      ok: {"Updated enfermedad", "application/json", EnfermedadHttpResponseDTO},
      not_found: {"Enfermedad not found", "application/json", EnfermedadErrorHttpResponseDTO},
      conflict: {"Nombre already exists", "application/json", EnfermedadErrorHttpResponseDTO},
      unprocessable_entity:
        {"Validation error", "application/json", EnfermedadErrorHttpResponseDTO}
    ]
  )

  def update(conn, %{"id" => id} = params) do
    dto = EnfermedadHttpMapper.to_update_dto(params)
    result = command_port(conn).update_enfermedad(id, dto, deps(conn))
    respond(conn, result, :ok)
  end

  operation(:delete,
    summary: "Delete enfermedad",
    parameters: [
      id: [in: :path, type: :integer, required: true, description: "Enfermedad ID"]
    ],
    responses: [
      no_content: "Enfermedad deleted",
      not_found: {"Enfermedad not found", "application/json", EnfermedadErrorHttpResponseDTO}
    ]
  )

  def delete(conn, %{"id" => id}) do
    result = command_port(conn).delete_enfermedad(id, deps(conn))
    respond(conn, result, :no_content)
  end

  defp deps(conn), do: Map.get(conn.assigns, :enfermedad_deps, [])

  defp command_port(conn),
    do: resolve_port(conn, :enfermedad_command_port, EnfermedadApplicationService)

  defp query_port(conn),
    do: resolve_port(conn, :enfermedad_query_port, EnfermedadApplicationService)

  defp resolve_port(conn, key, default) do
    Map.get(conn.assigns, key) || Application.get_env(:enfermedades_app, key, default)
  end

  defp respond(conn, {:ok, %EnfermedadResponseDTO{} = dto}, status) do
    conn
    |> put_status(status)
    |> json(EnfermedadHttpMapper.to_http_response(dto))
  end

  defp respond(conn, {:ok, %EnfermedadListResponseDTO{} = dto}, status) do
    conn
    |> put_status(status)
    |> json(EnfermedadHttpMapper.to_http_list_response(dto))
  end

  defp respond(conn, :ok, :no_content) do
    send_resp(conn, :no_content, "")
  end

  defp respond(conn, {:error, error}, _status) do
    {http_status, error_dto} = EnfermedadHttpMapper.to_error_response(error)

    conn
    |> put_status(http_status)
    |> json(error_dto)
  end
end
