defmodule EnfermedadesApp.Domain.Enfermedades.Exceptions.UnauthorizedEnfermedadActionException do
  @moduledoc """
  Domain exception indicating the actor lacks permissions for an enfermedad operation.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadException

  @default_code :unauthorized_enfermedad_action
  @default_message "User is not authorized to perform this enfermedad action"
  @context_keys [:id, :enfermedad_id, :user_id, :role, :required_role, :action]

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(opts) when is_list(opts) do
    EnfermedadException.build(__MODULE__, opts, @default_code, &build_message/1, @context_keys)
  end

  defp build_message(%{action: action, required_role: required_role}) do
    "Enfermedad action #{action} requires role #{required_role}"
  end

  defp build_message(%{action: action}) do
    "User is not authorized to perform enfermedad action: #{action}"
  end

  defp build_message(_details), do: @default_message
end
