defmodule EnfermedadesApp.Application.Users.DTOs.LoginUserDTO do
  @moduledoc """
  Input DTO carrying authentication credentials for logging in a User.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserDTO

  @fields [:email, :password]

  @type t :: %__MODULE__{
          email: String.t() | nil,
          password: String.t() | nil
        }

  defstruct @fields

  @doc """
  Builds a `LoginUserDTO` from an atom-keyed or string-keyed parameter map.
  """
  @spec from_params(map() | term()) :: t()
  def from_params(params) when is_map(params) do
    {_present, attrs} = UserDTO.extract_params(params, @fields)
    struct(__MODULE__, attrs)
  end

  def from_params(_params), do: %__MODULE__{}
end
