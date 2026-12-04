defmodule EnfermedadesApp.Domain.Users.Exceptions.UserException do
  @moduledoc """
  Shared helpers for building and inspecting User domain exceptions.

  All exceptions under `EnfermedadesApp.Domain.Users.Exceptions` expose a
  consistent shape (`:code`, `:message`, and `:details`) so application services
  and API/web adapters can handle domain failures uniformly without coupling the
  domain layer to HTTP or persistence concerns.
  """

  @type t :: %{
          __struct__: module(),
          __exception__: true,
          code: atom(),
          message: String.t(),
          details: map()
        }

  @exception_namespace "Elixir.EnfermedadesApp.Domain.Users.Exceptions."

  @doc """
  Builds an exception struct for `module` from keyword options.

  Recognizes `:code`, `:message`, `:details`, and arbitrary `context_keys`
  which are promoted into `:details` unless already present.
  """
  @spec build(module(), keyword(), atom(), (map() -> String.t()), [atom()]) :: t()
  def build(module, opts, default_code, message_builder, context_keys \\ [])
      when is_atom(module) and is_list(opts) and is_atom(default_code) and
             is_function(message_builder, 1) and is_list(context_keys) do
    code = Keyword.get(opts, :code, default_code)
    details = extract_details(opts, context_keys)

    message =
      case Keyword.get(opts, :message) do
        msg when is_binary(msg) and msg != "" -> msg
        _ -> message_builder.(details)
      end

    struct!(module, code: code, message: message, details: details)
  end

  @doc """
  Returns `true` if `term` is a User domain exception struct.
  """
  @spec domain_exception?(term()) :: boolean()
  def domain_exception?(%{__struct__: module, __exception__: true}) do
    module
    |> Atom.to_string()
    |> String.starts_with?(@exception_namespace)
  end

  def domain_exception?(_), do: false

  @doc """
  Converts a User domain exception struct into a plain map for adapter layers.
  """
  @spec to_map(t()) :: %{code: atom(), message: String.t(), details: map()}
  def to_map(%{__exception__: true, code: code, message: message, details: details}) do
    %{code: code, message: message, details: details}
  end

  defp extract_details(opts, context_keys) do
    base_details =
      case Keyword.get(opts, :details) do
        details when is_map(details) -> details
        _ -> %{}
      end

    context_details =
      opts
      |> Keyword.take(context_keys)
      |> Enum.reject(fn {_key, value} -> is_nil(value) end)
      |> Map.new()

    context_details
    |> normalize_id_key()
    |> Map.merge(base_details)
  end

  defp normalize_id_key(%{id: id} = details) when not is_map_key(details, :user_id) do
    details
    |> Map.delete(:id)
    |> Map.put(:user_id, id)
  end

  defp normalize_id_key(details), do: details
end
