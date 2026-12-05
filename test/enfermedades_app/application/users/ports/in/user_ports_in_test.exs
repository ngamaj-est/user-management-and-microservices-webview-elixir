defmodule EnfermedadesApp.Application.Users.Ports.In.UserPortsInTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Users.Ports.In.{
    UserAuthPort,
    UserCommandPort,
    UserQueryPort
  }

  describe "UserCommandPort" do
    test "defines command and lifecycle callbacks" do
      callbacks = UserCommandPort.behaviour_info(:callbacks)

      assert {:create_user, 2} in callbacks
      assert {:update_user, 3} in callbacks
      assert {:delete_user, 2} in callbacks
      assert {:activate_user, 2} in callbacks
      assert {:deactivate_user, 2} in callbacks
      assert {:change_password, 3} in callbacks
    end
  end

  describe "UserQueryPort" do
    test "defines read and list query callbacks" do
      callbacks = UserQueryPort.behaviour_info(:callbacks)

      assert {:get_user_by_id, 2} in callbacks
      assert {:get_user_by_email, 2} in callbacks
      assert {:list_users, 2} in callbacks
    end
  end

  describe "UserAuthPort" do
    test "defines authentication callbacks" do
      callbacks = UserAuthPort.behaviour_info(:callbacks)

      assert {:login, 2} in callbacks
    end
  end
end
