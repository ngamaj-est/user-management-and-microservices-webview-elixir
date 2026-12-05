defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.UserErrorHttpResponseDTO do
  @moduledoc """
  HTTP/OpenAPI error response DTO and HTTP status code mapper for User domain exceptions.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Domain.Users.Exceptions.{
    InvalidUserCredentialsException,
    InvalidUserDataException,
    UnauthorizedUserActionException,
    UserAlreadyExistsException,
    UserException,
    UserInactiveException,
    UserNotFoundException
  }

  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "UserErrorResponse",
    description: "Structured JSON error response mapped from User domain exceptions.",
    type: :object,
    required: [:error],
    properties: %{
      error: %Schema{
        type: :object,
        required: [:code, :message, :details],
        properties: %{
          code: %Schema{type: :string, example: "user_not_found"},
          message: %Schema{type: :string, example: "User with id 1 was not found"},
          details: %Schema{type: :object, additionalProperties: true}
        }
      }
    }
  })

  @doc """
  Maps a User domain exception or generic error term to a `UserErrorHttpResponseDTO`.
  """
  @spec from_error(term()) :: t()
  def from_error(error) do
    error_map =
      if UserException.domain_exception?(error) do
        UserException.to_map(error)
      else
        %{code: :internal_server_error, message: "Unexpected error", details: %{}}
      end

    %__MODULE__{error: error_map}
  end

  @doc """
  Returns the appropriate HTTP status code for a User domain exception.
  """
  @spec http_status(term()) :: pos_integer()
  def http_status(%UserNotFoundException{}), do: 404
  def http_status(%UserAlreadyExistsException{}), do: 409
  def http_status(%InvalidUserDataException{}), do: 422
  def http_status(%InvalidUserCredentialsException{}), do: 401
  def http_status(%UserInactiveException{}), do: 403
  def http_status(%UnauthorizedUserActionException{}), do: 403
  def http_status(_), do: 500
end
