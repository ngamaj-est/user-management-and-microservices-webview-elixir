defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.EnfermedadErrorHttpResponseDTO do
  @moduledoc """
  HTTP/OpenAPI error response DTO and HTTP status code mapper for Enfermedad
  domain exceptions.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.{
    EnfermedadAlreadyExistsException,
    EnfermedadException,
    EnfermedadNotFoundException,
    InvalidEnfermedadDataException,
    UnauthorizedEnfermedadActionException
  }

  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "EnfermedadErrorResponse",
    description: "Structured JSON error response mapped from Enfermedad domain exceptions.",
    type: :object,
    required: [:error],
    properties: %{
      error: %Schema{
        type: :object,
        required: [:code, :message, :details],
        properties: %{
          code: %Schema{type: :string, example: "enfermedad_not_found"},
          message: %Schema{type: :string, example: "Enfermedad with id 1 was not found"},
          details: %Schema{type: :object, additionalProperties: true}
        }
      }
    }
  })

  @doc """
  Maps an Enfermedad domain exception or generic error term to an
  `EnfermedadErrorHttpResponseDTO`.
  """
  @spec from_error(term()) :: t()
  def from_error(error) do
    error_map =
      if EnfermedadException.domain_exception?(error) do
        EnfermedadException.to_map(error)
      else
        %{code: :internal_server_error, message: "Unexpected error", details: %{}}
      end

    %__MODULE__{error: error_map}
  end

  @doc """
  Returns the appropriate HTTP status code for an Enfermedad domain exception.
  """
  @spec http_status(term()) :: pos_integer()
  def http_status(%EnfermedadNotFoundException{}), do: 404
  def http_status(%EnfermedadAlreadyExistsException{}), do: 409
  def http_status(%InvalidEnfermedadDataException{}), do: 422
  def http_status(%UnauthorizedEnfermedadActionException{}), do: 403
  def http_status(_), do: 500
end
