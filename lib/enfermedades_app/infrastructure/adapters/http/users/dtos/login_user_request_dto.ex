defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.LoginUserRequestDTO do
  @moduledoc """
  HTTP/OpenAPI request DTO for User login authentication.
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Users.DTOs.LoginUserDTO
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "LoginUserRequest",
    description: "Credentials required to authenticate a user.",
    type: :object,
    required: [:email, :password],
    properties: %{
      email: %Schema{type: :string, format: :email, example: "admin@crud.com"},
      password: %Schema{type: :string, format: :password, example: "Admin123*"}
    }
  })

  @doc """
  Maps this HTTP request DTO or raw params map to an Application `LoginUserDTO`.
  """
  @spec to_application_dto(t() | map()) :: LoginUserDTO.t()
  def to_application_dto(%__MODULE__{} = dto) do
    dto
    |> Map.from_struct()
    |> LoginUserDTO.from_params()
  end

  def to_application_dto(params), do: LoginUserDTO.from_params(params)
end
