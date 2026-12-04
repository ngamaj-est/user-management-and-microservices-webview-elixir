defmodule EnfermedadesApp.Domain.Users.Ports.PasswordHasherPort do
  @moduledoc """
  Outbound port for hashing and verifying user passwords.
  """

  @callback hash_password(raw_password :: String.t()) :: String.t()

  @callback verify_password(raw_password :: String.t(), password_hash :: String.t()) :: boolean()
end
