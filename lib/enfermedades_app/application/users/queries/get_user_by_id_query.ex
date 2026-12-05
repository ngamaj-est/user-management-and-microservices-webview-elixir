defmodule EnfermedadesApp.Application.Users.Queries.GetUserByIdQuery do
  @moduledoc """
  Application query that retrieves a single User by unique identifier.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Application.Users.Mappers.UserMapper
  alias EnfermedadesApp.Application.Users.UserSupport

  @doc """
  Fetches the user identified by `user_id` and maps it to `UserResponseDTO`.
  """
  @spec execute(integer() | String.t(), keyword()) ::
          {:ok, UserResponseDTO.t()} | {:error, term()}
  def execute(user_id, opts \\ []) when is_list(opts) do
    user_repo = UserSupport.resolve_adapter!(opts, :user_repository, :user_repository_adapter)

    with {:ok, user} <- user_repo.get_by_id(user_id) do
      {:ok, UserMapper.to_response(user)}
    end
  end
end
