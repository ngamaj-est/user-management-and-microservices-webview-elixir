defmodule EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadAlreadyExistsException do
  @moduledoc """
  Domain exception indicating a uniqueness violation when an enfermedad already exists.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadException

  @default_code :enfermedad_already_exists
  @default_message "Enfermedad already exists"
  @context_keys [:nombre, :id, :enfermedad_id]

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(opts) when is_list(opts) do
    EnfermedadException.build(__MODULE__, opts, @default_code, &build_message/1, @context_keys)
  end

  defp build_message(%{nombre: nombre}), do: "Enfermedad '#{nombre}' already exists"
  defp build_message(_details), do: @default_message
end
