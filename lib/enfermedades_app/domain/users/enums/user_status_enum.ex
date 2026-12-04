defmodule EnfermedadesApp.Domain.Users.Enums.UserStatusEnum do
  @type t :: :active | :inactive

  @active :active
  @inactive :inactive

  def active, do: @active
  def inactive, do: @inactive
  def values, do: [@active, @inactive]

  def parse(status) when status in [@active, @inactive], do: {:ok, status}

  def parse(status) when is_binary(status) do
    case String.downcase(String.trim(status)) do
      "active" -> {:ok, @active}
      "inactive" -> {:ok, @inactive}
      _ -> {:error, :invalid_user_status}
    end
  end

  def parse(_), do: {:error, :invalid_user_status}

  def label(@active), do: "Active"
  def label(@inactive), do: "Inactive"
end
