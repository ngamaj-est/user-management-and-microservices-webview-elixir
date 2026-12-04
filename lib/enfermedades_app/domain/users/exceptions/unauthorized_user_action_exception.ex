defmodule EnfermedadesApp.Domain.Users.Exceptions.UnauthorizedUserActionException do
  @moduledoc """
  Domain exception indicating the user lacks permissions for a requested action.
  """

  alias EnfermedadesApp.Domain.Users.Exceptions.UserException

  @default_code :unauthorized_user_action
  @default_message "User is not authorized to perform this action"
  @context_keys [:id, :user_id, :role, :required_role, :action]

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(opts) when is_list(opts) do
    UserException.build(__MODULE__, opts, @default_code, &build_message/1, @context_keys)
  end

  defp build_message(%{action: action, required_role: required_role}) do
    "Action #{action} requires role #{required_role}"
  end

  defp build_message(%{action: action}) do
    "User is not authorized to perform action: #{action}"
  end

  defp build_message(_details), do: @default_message
end
