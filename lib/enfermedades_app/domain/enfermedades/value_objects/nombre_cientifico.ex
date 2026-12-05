defmodule EnfermedadesApp.Domain.Enfermedades.ValueObjects.NombreCientifico do
  @moduledoc """
  Value object representing the scientific name (`nombre_cientifico`) of an Enfermedad.
  """

  alias EnfermedadesApp.Domain.Enfermedades.ValueObjects.ValueObjectHelper

  @min_length 2
  @max_length 100

  @type t :: %__MODULE__{value: String.t()}

  @enforce_keys [:value]
  defstruct [:value]

  @doc """
  Validates and normalizes a scientific name (`2..100` chars).
  """
  @spec new(term()) :: {:ok, t()} | {:error, :invalid_nombre_cientifico}
  def new(raw) do
    with {:ok, value} <-
           ValueObjectHelper.normalize_text(
             raw,
             @min_length,
             @max_length,
             :invalid_nombre_cientifico
           ) do
      {:ok, %__MODULE__{value: value}}
    end
  end
end
