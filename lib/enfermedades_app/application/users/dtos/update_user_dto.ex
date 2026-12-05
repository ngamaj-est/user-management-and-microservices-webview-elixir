defmodule EnfermedadesApp.Application.Users.DTOs.UpdateUserDTO do
  @moduledoc """
  Input DTO carrying partial attributes to update an existing User.

  Tracks `:provided_fields` when built via `from_params/1` so omitted fields
  stay untouched while explicitly supplied values (including `nil`) are passed
  to domain validation.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserDTO

  @fields [:name, :email, :password, :role, :role_id, :status]

  @type t :: %__MODULE__{
          name: String.t() | nil,
          email: String.t() | nil,
          password: String.t() | nil,
          role: atom() | integer() | String.t() | nil,
          role_id: integer() | String.t() | nil,
          status: atom() | String.t() | nil,
          provided_fields: [atom()] | nil
        }

  defstruct @fields ++ [provided_fields: nil]

  @doc """
  Builds an `UpdateUserDTO` from an atom-keyed or string-keyed parameter map.
  """
  @spec from_params(map() | term()) :: t()
  def from_params(params) when is_map(params) do
    {present, attrs} = UserDTO.extract_params(params, @fields)

    attrs =
      attrs
      |> UserDTO.normalize_role_id()
      |> Map.put(:provided_fields, present)

    struct(__MODULE__, attrs)
  end

  def from_params(_params), do: %__MODULE__{provided_fields: []}

  @doc """
  Converts the DTO into a map of attributes suitable for `User.update/2`,
  excluding `:password` (which must be hashed by the use case before updating).
  """
  @spec to_domain_attrs(t()) :: map()
  def to_domain_attrs(%__MODULE__{provided_fields: fields} = dto) when is_list(fields) do
    fields
    |> Enum.reject(&(&1 == :password))
    |> Map.new(fn field -> {field, Map.get(dto, field)} end)
  end

  def to_domain_attrs(%__MODULE__{} = dto) do
    @fields
    |> Enum.reject(&(&1 == :password))
    |> Enum.reduce(%{}, fn field, acc ->
      case Map.get(dto, field) do
        nil -> acc
        value -> Map.put(acc, field, value)
      end
    end)
  end
end
