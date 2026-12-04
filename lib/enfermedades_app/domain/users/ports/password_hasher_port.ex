defmodule EnfermedadesApp.Domain.Users.Ports.PasswordHasherPort do
  @moduledoc """
  Outbound port for hashing and verifying user passwords.

  Decouples domain and application authentication logic from concrete hashing
  libraries (such as Bcrypt).
  """

  @doc """
  Hashes a raw plaintext password into a secure password digest.
  """
  @callback hash_password(raw_password :: String.t()) :: String.t()

  @doc """
  Verifies a raw plaintext password against a stored password hash.
  """
  @callback verify_password(raw_password :: String.t(), password_hash :: String.t()) :: boolean()
end
