defmodule EnfermedadesApp.Application.Users.DTOs.ChangePasswordDTO do
  @moduledoc """
  Input DTO for changing an existing User's password.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserDTO

  @fields [:current_password, :new_password]

  @type t :: %__MODULE__{
          current_password: String.t() | nil,
          new_password: String.t() | nil
        }

  defstruct @fields

  @doc """
  Builds a `ChangePasswordDTO` from an atom-keyed or string-keyed parameter map.
  """
  @spec from_params(map() | term()) :: t()
  def from_params(params) when is_map(params) do
    {_present, attrs} = UserDTO.extract_params(params, @fields)
    struct(__MODULE__, attrs)
  end

  def from_params(_params), do: %__MODULE__{}
end
