defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.UserHttpResponseDTO do
  @moduledoc """
  HTTP/OpenAPI single-user response envelope (`%{data: UserHttpDTO}`).
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.UserHttpDTO

  OpenApiSpex.schema(%{
    title: "UserResponse",
    description: "Standard JSON envelope for a single user resource.",
    type: :object,
    required: [:data],
    properties: %{
      data: UserHttpDTO
    }
  })

  @doc """
  Wraps an Application `UserResponseDTO` in a `UserHttpResponseDTO`.
  """
  @spec from_application(UserResponseDTO.t()) :: t()
  def from_application(%UserResponseDTO{} = dto) do
    %__MODULE__{data: UserHttpDTO.from_application(dto)}
  end
end
