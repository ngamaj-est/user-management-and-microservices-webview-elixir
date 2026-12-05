defmodule EnfermedadesApp.Application.Users.DTOs.AuthUserResponseDTO do
  @moduledoc """
  Output DTO returned upon successful User authentication.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Domain.Users.Models.User

  @derive Jason.Encoder

  @type t :: %__MODULE__{
          user: UserResponseDTO.t(),
          token: String.t(),
          token_type: String.t()
        }

  @enforce_keys [:user, :token]
  defstruct [:user, :token, token_type: "Bearer"]

  @doc """
  Builds an `AuthUserResponseDTO` from a `%User{}` entity and signed token.
  """
  @spec from_domain(User.t(), String.t(), keyword()) :: t()
  def from_domain(%User{} = user, token, opts \\ [])
      when is_binary(token) and is_list(opts) do
    %__MODULE__{
      user: UserResponseDTO.from_domain(user),
      token: token,
      token_type: Keyword.get(opts, :token_type, "Bearer")
    }
  end

  @doc """
  Converts the auth response DTO into a plain map.
  """
  @spec to_map(t()) :: map()
  def to_map(%__MODULE__{} = dto) do
    %{
      user: UserResponseDTO.to_map(dto.user),
      token: dto.token,
      token_type: dto.token_type
    }
  end
end
