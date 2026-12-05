defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.UserHttpDTO do
  @moduledoc """
  HTTP/OpenAPI resource representation of a public User object.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "User",
    description: "Public representation of a user without sensitive credentials.",
    type: :object,
    required: [:id, :name, :email, :role, :role_id, :status],
    properties: %{
      id: %Schema{type: :integer, example: 1},
      name: %Schema{type: :string, example: "Ana Perez"},
      email: %Schema{type: :string, format: :email, example: "ana@example.com"},
      role: %Schema{type: :string, enum: ["admin", "user", "estudiante"], example: "user"},
      role_id: %Schema{type: :integer, example: 2},
      role_label: %Schema{type: :string, example: "User"},
      status: %Schema{type: :string, enum: ["active", "inactive"], example: "active"},
      status_label: %Schema{type: :string, example: "Active"},
      created_at: %Schema{type: :string, format: :"date-time", nullable: true},
      updated_at: %Schema{type: :string, format: :"date-time", nullable: true}
    }
  })

  @doc """
  Maps an Application `UserResponseDTO` into a `UserHttpDTO`.
  """
  @spec from_application(UserResponseDTO.t()) :: t()
  def from_application(%UserResponseDTO{} = dto) do
    %__MODULE__{
      id: dto.id,
      name: dto.name,
      email: dto.email,
      role: dto.role,
      role_id: dto.role_id,
      role_label: dto.role_label,
      status: dto.status,
      status_label: dto.status_label,
      created_at: dto.created_at,
      updated_at: dto.updated_at
    }
  end
end
