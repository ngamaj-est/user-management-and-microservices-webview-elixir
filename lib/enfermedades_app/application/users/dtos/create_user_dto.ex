defmodule EnfermedadesApp.Application.Users.DTOs.CreateUserDTO do
  @moduledoc """
  Input DTO carrying attributes to create a new User.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserDTO

  @fields [:name, :email, :password, :role, :role_id, :status]

  @type t :: %__MODULE__{
          name: String.t() | nil,
          email: String.t() | nil,
          password: String.t() | nil,
          role: atom() | integer() | String.t() | nil,
          role_id: integer() | String.t() | nil,
          status: atom() | String.t() | nil
        }

  defstruct @fields

  @doc """
  Builds a `CreateUserDTO` from an atom-keyed or string-keyed parameter map.
  """
  @spec from_params(map() | term()) :: t()
  def from_params(params) when is_map(params) do
    {_present, attrs} = UserDTO.extract_params(params, @fields)
    struct(__MODULE__, UserDTO.normalize_role_id(attrs))
  end

  def from_params(_params), do: %__MODULE__{}
end
