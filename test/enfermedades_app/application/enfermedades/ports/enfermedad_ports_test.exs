defmodule EnfermedadesApp.Application.Enfermedades.Ports.EnfermedadPortsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Enfermedades.Ports.In.{
    EnfermedadCommandPort,
    EnfermedadQueryPort
  }

  alias EnfermedadesApp.Application.Enfermedades.Ports.Out.{
    EnfermedadEventPublisherPort,
    EnfermedadReadQueryPort
  }

  describe "EnfermedadCommandPort" do
    test "defines create, update, and delete callbacks" do
      callbacks = EnfermedadCommandPort.behaviour_info(:callbacks)

      assert {:create_enfermedad, 2} in callbacks
      assert {:update_enfermedad, 3} in callbacks
      assert {:delete_enfermedad, 2} in callbacks
    end
  end

  describe "EnfermedadQueryPort" do
    test "defines read and list callbacks" do
      callbacks = EnfermedadQueryPort.behaviour_info(:callbacks)

      assert {:get_enfermedad_by_id, 2} in callbacks
      assert {:get_enfermedad_by_nombre, 2} in callbacks
      assert {:list_enfermedades, 2} in callbacks
    end
  end

  describe "EnfermedadEventPublisherPort" do
    test "defines publish and publish_all callbacks" do
      callbacks = EnfermedadEventPublisherPort.behaviour_info(:callbacks)

      assert {:publish, 1} in callbacks
      assert {:publish_all, 1} in callbacks
    end
  end

  describe "EnfermedadReadQueryPort" do
    test "defines paginated list and count callbacks" do
      callbacks = EnfermedadReadQueryPort.behaviour_info(:callbacks)

      assert {:list_paginated, 1} in callbacks
      assert {:count, 1} in callbacks
    end
  end
end
