defmodule EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadNotFoundException do
  @moduledoc """
  Domain exception indicating that a requested enfermedad does not exist.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadException

  @default_code :enfermedad_not_found
  @default_message "Enfermedad not found"
  @context_keys [:id, :enfermedad_id, :nombre]

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(opts) when is_list(opts) do
    EnfermedadException.build(__MODULE__, opts, @default_code, &build_message/1, @context_keys)
  end

  defp build_message(%{enfermedad_id: id}), do: "Enfermedad with id #{id} was not found"
  defp build_message(%{nombre: nombre}), do: "Enfermedad '#{nombre}' was not found"
  defp build_message(_details), do: @default_message
end
