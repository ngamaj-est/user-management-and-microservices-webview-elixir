defmodule EnfermedadesApp.Domain.Users.ValueObjects.Password do
  def validate_raw(raw) when is_binary(raw) do
    if String.length(raw) >= 6, do: :ok, else: {:error, :invalid_user_password}
  end

  def validate_raw(_), do: {:error, :invalid_user_password}
end
