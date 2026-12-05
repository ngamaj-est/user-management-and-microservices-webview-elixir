defmodule EnfermedadesApp.Domain.Enfermedades.ValueObjects.Medicamentos do
  @moduledoc """
  Value object representing the medications (`medicamentos`) for an Enfermedad.
  """

  alias EnfermedadesApp.Domain.Enfermedades.ValueObjects.ValueObjectHelper

  @min_length 2
  @max_length 200

  @type t :: %__MODULE__{value: String.t()}

  @enforce_keys [:value]
  defstruct [:value]

  @doc """
  Validates and normalizes medications from a comma-separated string or list of strings (`2..200` chars).
  """
  @spec new(term()) :: {:ok, t()} | {:error, :invalid_medicamentos}
  def new(raw) do
    with {:ok, value} <-
           ValueObjectHelper.normalize_comma_list(
             raw,
             @min_length,
             @max_length,
             :invalid_medicamentos
           ) do
      {:ok, %__MODULE__{value: value}}
    end
  end

  @doc """
  Returns the medications as a list of trimmed strings.
  """
  @spec to_list(t()) :: [String.t()]
  def to_list(%__MODULE__{value: value}), do: ValueObjectHelper.split_items(value)
end
