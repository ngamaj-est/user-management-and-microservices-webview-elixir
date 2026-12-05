defmodule EnfermedadesApp.Domain.Enfermedades.ValueObjects.Sintomas do
  @moduledoc """
  Value object representing the symptoms (`sintomas`) of an Enfermedad.
  """

  alias EnfermedadesApp.Domain.Enfermedades.ValueObjects.ValueObjectHelper

  @min_length 3
  @max_length 500

  @type t :: %__MODULE__{value: String.t()}

  @enforce_keys [:value]
  defstruct [:value]

  @doc """
  Validates and normalizes symptoms from a comma-separated string or list of strings (`3..500` chars).
  """
  @spec new(term()) :: {:ok, t()} | {:error, :invalid_sintomas}
  def new(raw) do
    with {:ok, value} <-
           ValueObjectHelper.normalize_comma_list(
             raw,
             @min_length,
             @max_length,
             :invalid_sintomas
           ) do
      {:ok, %__MODULE__{value: value}}
    end
  end

  @doc """
  Returns the symptoms as a list of trimmed strings.
  """
  @spec to_list(t()) :: [String.t()]
  def to_list(%__MODULE__{value: value}), do: ValueObjectHelper.split_items(value)
end
