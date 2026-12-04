defmodule EnfermedadesApp.Domain.Users.Exceptions.UserInactiveException do
  @moduledoc """
  Domain exception indicating an operation cannot proceed because the user is inactive.
  """

  alias EnfermedadesApp.Domain.Users.Exceptions.UserException

  @default_code :user_inactive
  @default_message "User account is inactive"
  @context_keys [:id, :user_id, :email, :status]

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(opts) when is_list(opts) do
    UserException.build(__MODULE__, opts, @default_code, &build_message/1, @context_keys)
  end

  defp build_message(%{email: email}), do: "User account for #{email} is inactive"
  defp build_message(%{user_id: user_id}), do: "User account #{user_id} is inactive"
  defp build_message(_details), do: @default_message
end
