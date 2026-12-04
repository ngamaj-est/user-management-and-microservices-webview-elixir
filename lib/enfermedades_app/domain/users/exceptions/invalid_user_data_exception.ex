defmodule EnfermedadesApp.Domain.Users.Exceptions.InvalidUserDataException do
  @moduledoc """
  Domain exception representing user entity or value-object validation errors.

  Maps domain error reason atoms produced by `User`, `Email`, `Password`,
  `UserRoleEnum`, and `UserStatusEnum` into structured exceptions.
  """

  alias EnfermedadesApp.Domain.Users.Exceptions.UserException

  @default_code :invalid_user_data
  @default_message "Invalid user data"
  @context_keys [:field, :value]

  @reason_specs %{
    invalid_user_name: %{
      field: :name,
      message: "User name must be a string with at least 3 characters"
    },
    invalid_user_email: %{
      field: :email,
      message: "User email format is invalid"
    },
    invalid_user_password: %{
      field: :password,
      message: "User password must be at least 6 characters long"
    },
    invalid_password_hash: %{
      field: :password_hash,
      message: "User password hash is invalid"
    },
    invalid_user_role: %{
      field: :role,
      message: "User role is invalid"
    },
    invalid_user_status: %{
      field: :status,
      message: "User status is invalid"
    }
  }

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(reason) when is_atom(reason) do
    from_reason(reason)
  end

  def exception(opts) when is_list(opts) do
    {reason, opts} = Keyword.pop(opts, :reason)
    opts = apply_reason_defaults(opts, reason)

    UserException.build(__MODULE__, opts, @default_code, &build_message/1, @context_keys)
  end

  @doc """
  Builds an `InvalidUserDataException` from a domain validation reason atom.
  """
  @spec from_reason(atom(), keyword()) :: %__MODULE__{}
  def from_reason(reason, opts \\ []) when is_atom(reason) and is_list(opts) do
    exception([{:reason, reason} | opts])
  end

  defp apply_reason_defaults(opts, nil), do: opts

  defp apply_reason_defaults(opts, reason) when is_atom(reason) do
    spec = Map.get(@reason_specs, reason, %{})

    opts
    |> Keyword.put_new(:code, reason)
    |> maybe_put_field(Map.get(spec, :field))
    |> maybe_put_message(Map.get(spec, :message))
  end

  defp maybe_put_field(opts, nil), do: opts
  defp maybe_put_field(opts, field), do: Keyword.put_new(opts, :field, field)

  defp maybe_put_message(opts, nil), do: opts
  defp maybe_put_message(opts, message), do: Keyword.put_new(opts, :message, message)

  defp build_message(%{field: field}), do: "Invalid value for user field: #{field}"
  defp build_message(_details), do: @default_message
end
