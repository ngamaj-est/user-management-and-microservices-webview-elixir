defmodule EnfermedadesApp.Infrastructure.Security.BcryptPasswordHasher do
  @moduledoc """
  Bcrypt implementation of `PasswordHasherPort`.
  """

  @behaviour EnfermedadesApp.Domain.Users.Ports.PasswordHasherPort

  @impl true
  def hash_password(raw_password) when is_binary(raw_password) do
    Bcrypt.hash_pwd_salt(raw_password)
  end

  @impl true
  def verify_password(raw_password, password_hash)
      when is_binary(raw_password) and is_binary(password_hash) do
    Bcrypt.verify_pass(raw_password, password_hash)
  end

  def verify_password(_raw_password, _password_hash) do
    Bcrypt.no_user_verify()
  end
end
