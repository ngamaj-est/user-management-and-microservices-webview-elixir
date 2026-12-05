defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.AuthHttpResponseDTO do
  @moduledoc """
  HTTP/OpenAPI authentication response envelope (`%{data: %{user: ..., token: ..., token_type: ...}}`).
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Users.DTOs.AuthUserResponseDTO
  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.UserHttpDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "AuthUserResponse",
    description: "Authentication response payload containing user details and bearer token.",
    type: :object,
    required: [:data],
    properties: %{
      data: %Schema{
        type: :object,
        required: [:user, :token, :token_type],
        properties: %{
          user: UserHttpDTO,
          token: %Schema{type: :string, example: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."},
          token_type: %Schema{type: :string, example: "Bearer"}
        }
      }
    }
  })

  @doc """
  Maps an Application `AuthUserResponseDTO` into an `AuthHttpResponseDTO`.
  """
  @spec from_application(AuthUserResponseDTO.t()) :: t()
  def from_application(%AuthUserResponseDTO{} = dto) do
    %__MODULE__{
      data: %{
        user: UserHttpDTO.from_application(dto.user),
        token: dto.token,
        token_type: dto.token_type
      }
    }
  end
end
