defmodule EnfermedadesApp.Application.Users.DTOs.UserResponseDTO do
  @moduledoc """
  Output DTO representing a safe public view of a User entity.

  Never exposes `password_hash`.
  """

  alias EnfermedadesApp.Domain.Users.Enums.{UserRoleEnum, UserStatusEnum}
  alias EnfermedadesApp.Domain.Users.Models.User

  @derive Jason.Encoder

  @type t :: %__MODULE__{
          id: integer() | String.t() | nil,
          name: String.t(),
          email: String.t(),
          role: UserRoleEnum.t(),
          role_id: pos_integer() | nil,
          role_label: String.t() | nil,
          status: UserStatusEnum.t(),
          status_label: String.t() | nil,
          created_at: DateTime.t() | NaiveDateTime.t() | nil,
          updated_at: DateTime.t() | NaiveDateTime.t() | nil
        }

  defstruct [
    :id,
    :name,
    :email,
    :role,
    :role_id,
    :role_label,
    :status,
    :status_label,
    :created_at,
    :updated_at
  ]

  @doc """
  Maps a `%User{}` domain entity to a `UserResponseDTO`.
  """
  @spec from_domain(User.t()) :: t()
  def from_domain(%User{} = user) do
    %__MODULE__{
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      role_id: role_id_for(user.role),
      role_label: role_label_for(user.role),
      status: user.status,
      status_label: status_label_for(user.status),
      created_at: user.created_at,
      updated_at: user.updated_at
    }
  end

  @doc """
  Maps a list of `%User{}` domain entities to a list of `UserResponseDTO` structs.
  """
  @spec from_domain_list([User.t()]) :: [t()]
  def from_domain_list(users) when is_list(users) do
    Enum.map(users, &from_domain/1)
  end

  @doc """
  Converts the DTO into a plain map for serialization.
  """
  @spec to_map(t()) :: map()
  def to_map(%__MODULE__{} = dto), do: Map.from_struct(dto)

  defp role_id_for(role) do
    if role in UserRoleEnum.values(), do: UserRoleEnum.to_id(role), else: nil
  end

  defp role_label_for(role) do
    if role in UserRoleEnum.values(), do: UserRoleEnum.label(role), else: nil
  end

  defp status_label_for(status) do
    if status in UserStatusEnum.values(), do: UserStatusEnum.label(status), else: nil
  end
end
