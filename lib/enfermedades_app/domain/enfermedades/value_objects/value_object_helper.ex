defmodule EnfermedadesApp.Domain.Enfermedades.ValueObjects.ValueObjectHelper do
  @moduledoc """
  Shared normalization and length-validation helpers for Enfermedades value objects.
  """

  @doc """
  Trims and collapses consecutive whitespace, then validates length in `min_len..max_len`.
  """
  @spec normalize_text(term(), pos_integer(), pos_integer(), atom()) ::
          {:ok, String.t()} | {:error, atom()}
  def normalize_text(raw, min_len, max_len, error_reason) when is_binary(raw) do
    normalized =
      raw
      |> String.trim()
      |> String.replace(~r/\s+/u, " ")

    len = String.length(normalized)

    if len >= min_len and len <= max_len do
      {:ok, normalized}
    else
      {:error, error_reason}
    end
  end

  def normalize_text(_raw, _min_len, _max_len, error_reason), do: {:error, error_reason}

  @doc """
  Normalizes a comma-separated string or list of strings into a clean comma-joined
  string, validating length within `min_len..max_len`.
  """
  @spec normalize_comma_list(term(), pos_integer(), pos_integer(), atom()) ::
          {:ok, String.t()} | {:error, atom()}
  def normalize_comma_list(raw, min_len, max_len, error_reason) when is_binary(raw) do
    raw
    |> String.split(",")
    |> normalize_comma_list(min_len, max_len, error_reason)
  end

  def normalize_comma_list(items, min_len, max_len, error_reason) when is_list(items) do
    if Enum.all?(items, &is_binary/1) do
      cleaned =
        items
        |> Enum.map(&(&1 |> String.trim() |> String.replace(~r/\s+/u, " ")))
        |> Enum.reject(&(&1 == ""))
        |> Enum.uniq()

      joined = Enum.join(cleaned, ", ")
      len = String.length(joined)

      if cleaned != [] and len >= min_len and len <= max_len do
        {:ok, joined}
      else
        {:error, error_reason}
      end
    else
      {:error, error_reason}
    end
  end

  def normalize_comma_list(_raw, _min_len, _max_len, error_reason), do: {:error, error_reason}

  @doc """
  Splits a normalized comma-joined value object string into individual items.
  """
  @spec split_items(String.t()) :: [String.t()]
  def split_items(value) when is_binary(value) do
    value
    |> String.split(",")
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end
end
