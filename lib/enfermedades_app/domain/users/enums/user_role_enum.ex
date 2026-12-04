defmodule EnfermedadesApp.Domain.Users.Enums.UserRoleEnum do
  @type t :: :admin | :user | :estudiante

  @admin :admin
  @user :user
  @estudiante :estudiante

  def admin, do: @admin
  def user, do: @user
  def estudiante, do: @estudiante
  def values, do: [@admin, @user, @estudiante]

  def to_id(@admin), do: 1
  def to_id(@user), do: 2
  def to_id(@estudiante), do: 3

  def from_id(1), do: {:ok, @admin}
  def from_id(2), do: {:ok, @user}
  def from_id(3), do: {:ok, @estudiante}
  def from_id(_), do: {:error, :invalid_user_role}

  def parse(role) when role in [@admin, @user, @estudiante], do: {:ok, role}
  def parse(id) when is_integer(id), do: from_id(id)

  def parse(role) when is_binary(role) do
    case String.downcase(String.trim(role)) do
      "admin" -> {:ok, @admin}
      "user" -> {:ok, @user}
      "estudiante" -> {:ok, @estudiante}
      _ -> {:error, :invalid_user_role}
    end
  end

  def parse(_), do: {:error, :invalid_user_role}

  def label(@admin), do: "Admin"
  def label(@user), do: "User"
  def label(@estudiante), do: "Estudiante"
end
