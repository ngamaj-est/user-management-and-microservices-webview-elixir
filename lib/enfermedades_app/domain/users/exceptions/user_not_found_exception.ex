defmodule EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException do
  @moduledoc """
  Domain exception indicating that a requested user does not exist.
  """

  alias EnfermedadesApp.Domain.Users.Exceptions.UserException

  @default_code :user_not_found
  @default_message "User not found"
  @context_keys [:id, :user_id, :email]

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(opts) when is_list(opts) do
    UserException.build(__MODULE__, opts, @default_code, &build_message/1, @context_keys)
  end

  defp build_message(%{user_id: user_id}), do: "User with id #{user_id} was not found"
  defp build_message(%{email: email}), do: "User with email #{email} was not found"
  defp build_message(_details), do: @default_message
end
