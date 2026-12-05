defmodule EnfermedadesApp.Application.Users.Ports.Out.UserPortsOutTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Users.Ports.Out.{
    UserEventPublisherPort,
    UserNotificationPort,
    UserReadQueryPort
  }

  describe "UserEventPublisherPort" do
    test "defines publish and publish_all callbacks" do
      callbacks = UserEventPublisherPort.behaviour_info(:callbacks)

      assert {:publish, 1} in callbacks
      assert {:publish_all, 1} in callbacks
    end
  end

  describe "UserNotificationPort" do
    test "defines user notification callbacks" do
      callbacks = UserNotificationPort.behaviour_info(:callbacks)

      assert {:notify_welcome, 1} in callbacks
      assert {:notify_password_changed, 1} in callbacks
      assert {:notify_status_changed, 1} in callbacks
    end
  end

  describe "UserReadQueryPort" do
    test "defines paginated list and count callbacks" do
      callbacks = UserReadQueryPort.behaviour_info(:callbacks)

      assert {:list_paginated, 1} in callbacks
      assert {:count, 1} in callbacks
    end
  end
end
