defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.CreateUserRequestDTO do
  @moduledoc """
  HTTP/OpenAPI request DTO for creating a new User.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Users.DTOs.CreateUserDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "CreateUserRequest",
    description: "Payload required to register or create a new user.",
    type: :object,
    required: [:name, :email, :password],
    properties: %{
      name: %Schema{type: :string, minLength: 3, maxLength: 100, example: "Ana Perez"},
      email: %Schema{type: :string, format: :email, maxLength: 150, example: "ana@example.com"},
      password: %Schema{type: :string, format: :password, minLength: 6, example: "Secret123*"},
      role: %Schema{type: :string, enum: ["admin", "user", "estudiante"], example: "user"},
      role_id: %Schema{type: :integer, minimum: 1, maximum: 3, example: 2},
      status: %Schema{type: :string, enum: ["active", "inactive"], example: "active"}
    }
  })

  @doc """
  Maps this HTTP request DTO or raw params map to an Application `CreateUserDTO`.
  """
  @spec to_application_dto(t() | map()) :: CreateUserDTO.t()
  def to_application_dto(%__MODULE__{} = dto) do
    dto
    |> Map.from_struct()
    |> CreateUserDTO.from_params()
  end

  def to_application_dto(params), do: CreateUserDTO.from_params(params)
end
