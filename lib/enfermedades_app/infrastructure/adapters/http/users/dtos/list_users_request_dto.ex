defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.ListUsersRequestDTO do
  @moduledoc """
  HTTP/OpenAPI query parameters DTO for listing and filtering Users.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Users.DTOs.ListUsersQueryDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "ListUsersRequest",
    description: "Query filters and pagination parameters for listing users.",
    type: :object,
    properties: %{
      status: %Schema{type: :string, enum: ["active", "inactive"], example: "active"},
      role: %Schema{type: :string, enum: ["admin", "user", "estudiante"], example: "user"},
      role_id: %Schema{type: :integer, minimum: 1, maximum: 3, example: 2},
      search: %Schema{type: :string, example: "ana"},
      page: %Schema{type: :integer, minimum: 1, default: 1, example: 1},
      per_page: %Schema{type: :integer, minimum: 1, maximum: 100, default: 20, example: 20}
    }
  })

  @doc """
  Maps this HTTP query DTO or raw query params map to an Application `ListUsersQueryDTO`.
  """
  @spec to_application_dto(t() | map()) :: ListUsersQueryDTO.t()
  def to_application_dto(%__MODULE__{} = dto) do
    dto
    |> Map.from_struct()
    |> ListUsersQueryDTO.from_params()
  end

  def to_application_dto(params), do: ListUsersQueryDTO.from_params(params)
end
