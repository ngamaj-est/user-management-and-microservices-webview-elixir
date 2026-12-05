defmodule EnfermedadesApp.Domain.Enfermedades.ValueObjects.NombreEnfermedad do
  @moduledoc """
  Value object representing the unique common name (`nombre`) of an Enfermedad.
  """

  alias EnfermedadesApp.Domain.Enfermedades.ValueObjects.ValueObjectHelper

  @min_length 2
  @max_length 100

  @type t :: %__MODULE__{value: String.t()}

  @enforce_keys [:value]
  defstruct [:value]

  @doc """
  Validates and normalizes an enfermedad name (`2..100` chars).
  """
  @spec new(term()) :: {:ok, t()} | {:error, :invalid_enfermedad_nombre}
  def new(raw) do
    with {:ok, value} <-
           ValueObjectHelper.normalize_text(
             raw,
             @min_length,
             @max_length,
             :invalid_enfermedad_nombre
           ) do
      {:ok, %__MODULE__{value: value}}
    end
  end
end
