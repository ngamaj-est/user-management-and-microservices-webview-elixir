defmodule EnfermedadesApp.Domain.Users.Exceptions.UserAlreadyExistsException do
  @moduledoc """
  Domain exception indicating a uniqueness violation when a user already exists.
  """

  alias EnfermedadesApp.Domain.Users.Exceptions.UserException

  @default_code :user_already_exists
  @default_message "User already exists"
  @context_keys [:email, :id, :user_id]

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(opts) when is_list(opts) do
    UserException.build(__MODULE__, opts, @default_code, &build_message/1, @context_keys)
  end

  defp build_message(%{email: email}), do: "User with email #{email} already exists"
  defp build_message(_details), do: @default_message
end
