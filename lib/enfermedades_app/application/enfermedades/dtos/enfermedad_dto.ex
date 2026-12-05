defmodule EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadDTO do
  @moduledoc """
  Shared helpers for safely mapping external parameters into Enfermedades
  Application DTOs without dynamically creating atoms.
  """

  @doc """
  Extracts `{present_fields, attrs_map}` from `params` for `allowed_keys`.

  When both an atom key and its string key exist, the atom key takes precedence.
  """
  @spec extract_params(map(), [atom()]) :: {[atom()], map()}
  def extract_params(params, allowed_keys) when is_map(params) and is_list(allowed_keys) do
    Enum.reduce(allowed_keys, {[], %{}}, fn key, {present, acc} ->
      case fetch_param(params, key) do
        {:ok, value} -> {[key | present], Map.put(acc, key, value)}
        :error -> {present, acc}
      end
    end)
    |> then(fn {present, acc} -> {Enum.reverse(present), acc} end)
  end

  def extract_params(_params, allowed_keys) when is_list(allowed_keys), do: {[], %{}}

  @doc """
  Fetches `key` from `params` checking the atom key first, then its string equivalent.
  """
  @spec fetch_param(map(), atom()) :: {:ok, term()} | :error
  def fetch_param(params, key) when is_map(params) and is_atom(key) do
    case Map.fetch(params, key) do
      {:ok, _value} = found -> found
      :error -> Map.fetch(params, Atom.to_string(key))
    end
  end

  @doc """
  Normalizes blank strings to `nil` and trims non-empty strings.
  """
  @spec normalize_blank(term()) :: term()
  def normalize_blank(value) when is_binary(value) do
    case String.trim(value) do
      "" -> nil
      trimmed -> trimmed
    end
  end

  def normalize_blank(value), do: value

  @doc """
  Parses an optional boolean query parameter (`true`/`false` or `"true"`/`"false"`).
  """
  @spec parse_optional_boolean(term()) :: boolean() | term() | nil
  def parse_optional_boolean(nil), do: nil
  def parse_optional_boolean(value) when is_boolean(value), do: value

  def parse_optional_boolean(value) when is_binary(value) do
    case value |> String.trim() |> String.downcase() do
      "" -> nil
      "true" -> true
      "1" -> true
      "false" -> false
      "0" -> false
      _ -> value
    end
  end

  def parse_optional_boolean(value), do: value

  @doc """
  Parses an integer value when possible, returning `default` otherwise.
  """
  @spec parse_integer(term(), term()) :: integer() | term()
  def parse_integer(value, _default) when is_integer(value), do: value

  def parse_integer(value, default) when is_binary(value) do
    case Integer.parse(String.trim(value)) do
      {parsed, ""} -> parsed
      _ -> default
    end
  end

  def parse_integer(_value, default), do: default

  @doc """
  Parses a positive integer clamped between `min` and `max`, returning `default` if invalid.
  """
  @spec parse_bounded_pos_integer(term(), pos_integer(), pos_integer(), pos_integer()) ::
          pos_integer()
  def parse_bounded_pos_integer(value, default, min, max) do
    case parse_integer(value, nil) do
      parsed when is_integer(parsed) and parsed >= min -> min(parsed, max)
      _ -> default
    end
  end
end
