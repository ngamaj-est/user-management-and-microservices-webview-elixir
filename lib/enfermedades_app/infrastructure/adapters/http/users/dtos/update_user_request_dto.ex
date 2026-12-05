defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.UpdateUserRequestDTO do
  @moduledoc """
  HTTP/OpenAPI request DTO for updating an existing User.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Users.DTOs.UpdateUserDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "UpdateUserRequest",
    description: "Partial or full payload for updating an existing user.",
    type: :object,
    properties: %{
      name: %Schema{type: :string, minLength: 3, maxLength: 100, example: "Ana Maria Perez"},
      email: %Schema{type: :string, format: :email, maxLength: 150, example: "ana@example.com"},
      password: %Schema{type: :string, format: :password, minLength: 6, example: "NewSecret123*"},
      role: %Schema{type: :string, enum: ["admin", "user", "estudiante"], example: "admin"},
      role_id: %Schema{type: :integer, minimum: 1, maximum: 3, example: 1},
      status: %Schema{type: :string, enum: ["active", "inactive"], example: "active"}
    }
  })

  @doc """
  Maps this HTTP request DTO or raw params map to an Application `UpdateUserDTO`.

  When given a struct, `nil` fields are omitted so partial updates leave
  unspecified attributes unchanged. When given raw params, explicit `nil`
  values are preserved for domain validation.
  """
  @spec to_application_dto(t() | map()) :: UpdateUserDTO.t()
  def to_application_dto(%__MODULE__{} = dto) do
    dto
    |> Map.from_struct()
    |> Enum.reject(fn {_key, value} -> is_nil(value) end)
    |> Map.new()
    |> UpdateUserDTO.from_params()
  end

  def to_application_dto(params), do: UpdateUserDTO.from_params(params)
end
