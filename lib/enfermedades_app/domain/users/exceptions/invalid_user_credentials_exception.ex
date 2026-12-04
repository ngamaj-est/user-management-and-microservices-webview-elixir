defmodule EnfermedadesApp.Domain.Users.Exceptions.InvalidUserCredentialsException do
  @moduledoc """
  Domain exception raised or returned when user authentication credentials fail.
  """

  alias EnfermedadesApp.Domain.Users.Exceptions.UserException

  @default_code :invalid_user_credentials
  @default_message "Invalid email or password"
  @context_keys [:email]

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(opts) when is_list(opts) do
    UserException.build(
      __MODULE__,
      opts,
      @default_code,
      fn _ -> @default_message end,
      @context_keys
    )
  end
end
