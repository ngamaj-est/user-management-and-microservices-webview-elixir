defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.ChangePasswordRequestDTO do
  @moduledoc """
  HTTP/OpenAPI request DTO for changing a User's password.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Users.DTOs.ChangePasswordDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "ChangePasswordRequest",
    description: "Payload required to change an authenticated user's password.",
    type: :object,
    required: [:current_password, :new_password],
    properties: %{
      current_password: %Schema{type: :string, format: :password, example: "OldSecret123*"},
      new_password: %Schema{
        type: :string,
        format: :password,
        minLength: 6,
        example: "NewSecret123*"
      }
    }
  })

  @doc """
  Maps this HTTP request DTO or raw params map to an Application `ChangePasswordDTO`.
  """
  @spec to_application_dto(t() | map()) :: ChangePasswordDTO.t()
  def to_application_dto(%__MODULE__{} = dto) do
    dto
    |> Map.from_struct()
    |> ChangePasswordDTO.from_params()
  end

  def to_application_dto(params), do: ChangePasswordDTO.from_params(params)
end
