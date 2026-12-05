defmodule EnfermedadesApp.Application.Users.Commands.DeleteUserCommand do
  @moduledoc """
  Application command that deletes an existing User and publishes `UserDeletedEvent`.
  """

  alias EnfermedadesApp.Application.Users.UserSupport
  alias EnfermedadesApp.Domain.Users.Events.UserDeletedEvent

  @doc """
  Deletes the user identified by `user_id`.
  """
  @spec execute(integer() | String.t(), keyword()) :: :ok | {:error, term()}
  def execute(user_id, opts \\ []) when is_list(opts) do
    user_repo = UserSupport.resolve_adapter!(opts, :user_repository, :user_repository_adapter)

    with {:ok, existing} <- user_repo.get_by_id(user_id),
         :ok <- user_repo.delete(user_id) do
      UserSupport.publish_event(UserDeletedEvent.new(existing), opts)
    end
  end
end
