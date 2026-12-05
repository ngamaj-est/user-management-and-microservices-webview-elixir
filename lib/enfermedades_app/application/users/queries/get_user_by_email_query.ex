defmodule EnfermedadesApp.Application.Users.Queries.GetUserByEmailQuery do
  @moduledoc """
  Application query that retrieves a single User by email address.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Application.Users.Mappers.UserMapper
  alias EnfermedadesApp.Application.Users.UserSupport

  @doc """
  Validates/normalizes `raw_email` and fetches the matching `UserResponseDTO`.
  """
  @spec execute(String.t(), keyword()) :: {:ok, UserResponseDTO.t()} | {:error, term()}
  def execute(raw_email, opts \\ []) when is_list(opts) do
    user_repo = UserSupport.resolve_adapter!(opts, :user_repository, :user_repository_adapter)

    with {:ok, normalized_email} <- UserSupport.validate_email(raw_email),
         {:ok, user} <- user_repo.get_by_email(normalized_email) do
      {:ok, UserMapper.to_response(user)}
    end
  end
end
