defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.Mappers.EnfermedadHttpMapper do
  @moduledoc """
  Mapper between HTTP transport parameters/OpenAPI DTOs and Application
  layer DTOs or Domain exceptions for the Enfermedades module.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    CreateEnfermedadDTO,
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO,
    ListEnfermedadesQueryDTO,
    UpdateEnfermedadDTO
  }

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.{
    CreateEnfermedadRequestDTO,
    EnfermedadErrorHttpResponseDTO,
    EnfermedadHttpResponseDTO,
    EnfermedadListHttpResponseDTO,
    ListEnfermedadesRequestDTO,
    UpdateEnfermedadRequestDTO
  }

  @doc """
  Extracts enfermedad payload params, supporting both flat JSON bodies and
  `%{"enfermedad" => ...}` wrappers.
  """
  @spec extract_body_params(map()) :: map()
  def extract_body_params(%{"enfermedad" => enfermedad_params}) when is_map(enfermedad_params) do
    enfermedad_params
  end

  def extract_body_params(%{enfermedad: enfermedad_params}) when is_map(enfermedad_params) do
    enfermedad_params
  end

  def extract_body_params(params) when is_map(params), do: Map.drop(params, ["id", :id])
  def extract_body_params(_params), do: %{}

  @doc """
  Maps HTTP create payload or request struct to `CreateEnfermedadDTO`.
  """
  @spec to_create_dto(CreateEnfermedadRequestDTO.t() | map()) :: CreateEnfermedadDTO.t()
  def to_create_dto(%CreateEnfermedadRequestDTO{} = dto) do
    CreateEnfermedadRequestDTO.to_application_dto(dto)
  end

  def to_create_dto(params) when is_map(params) do
    params
    |> extract_body_params()
    |> CreateEnfermedadRequestDTO.to_application_dto()
  end

  @doc """
  Maps HTTP update payload or request struct to `UpdateEnfermedadDTO`.
  """
  @spec to_update_dto(UpdateEnfermedadRequestDTO.t() | map()) :: UpdateEnfermedadDTO.t()
  def to_update_dto(%UpdateEnfermedadRequestDTO{} = dto) do
    UpdateEnfermedadRequestDTO.to_application_dto(dto)
  end

  def to_update_dto(params) when is_map(params) do
    params
    |> extract_body_params()
    |> UpdateEnfermedadRequestDTO.to_application_dto()
  end

  @doc """
  Maps HTTP query parameters or request struct to `ListEnfermedadesQueryDTO`.
  """
  @spec to_list_query_dto(ListEnfermedadesRequestDTO.t() | map()) ::
          ListEnfermedadesQueryDTO.t()
  def to_list_query_dto(params_or_dto) do
    ListEnfermedadesRequestDTO.to_application_dto(params_or_dto)
  end

  @doc """
  Maps an Application `EnfermedadResponseDTO` into an `EnfermedadHttpResponseDTO`.
  """
  @spec to_http_response(EnfermedadResponseDTO.t()) :: EnfermedadHttpResponseDTO.t()
  def to_http_response(%EnfermedadResponseDTO{} = dto) do
    EnfermedadHttpResponseDTO.from_application(dto)
  end

  @doc """
  Maps an Application `EnfermedadListResponseDTO` into an `EnfermedadListHttpResponseDTO`.
  """
  @spec to_http_list_response(EnfermedadListResponseDTO.t()) ::
          EnfermedadListHttpResponseDTO.t()
  def to_http_list_response(%EnfermedadListResponseDTO{} = dto) do
    EnfermedadListHttpResponseDTO.from_application(dto)
  end

  @doc """
  Maps a Domain exception or error term into
  `{http_status, EnfermedadErrorHttpResponseDTO.t()}`.
  """
  @spec to_error_response(term()) :: {pos_integer(), EnfermedadErrorHttpResponseDTO.t()}
  def to_error_response(error) do
    {
      EnfermedadErrorHttpResponseDTO.http_status(error),
      EnfermedadErrorHttpResponseDTO.from_error(error)
    }
  end
end
