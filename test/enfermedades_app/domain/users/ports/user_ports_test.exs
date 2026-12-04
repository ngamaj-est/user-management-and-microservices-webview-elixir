defmodule EnfermedadesApp.Domain.Users.Ports.UserPortsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Users.Ports.{
    PasswordHasherPort,
    TokenProviderPort,
    UserRepositoryPort
  }

  describe "UserRepositoryPort" do
    test "defines expected CRUDL and lookup callbacks" do
      callbacks = UserRepositoryPort.behaviour_info(:callbacks)

      assert {:create, 1} in callbacks
      assert {:get_by_id, 1} in callbacks
      assert {:get_by_email, 1} in callbacks
      assert {:list, 1} in callbacks
      assert {:update, 1} in callbacks
      assert {:delete, 1} in callbacks
      assert {:exists_by_email?, 1} in callbacks
    end
  end

  describe "PasswordHasherPort" do
    test "defines password hashing and verification callbacks" do
      callbacks = PasswordHasherPort.behaviour_info(:callbacks)

      assert {:hash_password, 1} in callbacks
      assert {:verify_password, 2} in callbacks
    end
  end

  describe "TokenProviderPort" do
    test "defines token generation and verification callbacks" do
      callbacks = TokenProviderPort.behaviour_info(:callbacks)

      assert {:generate_token, 1} in callbacks
      assert {:verify_token, 1} in callbacks
    end
  end
end
