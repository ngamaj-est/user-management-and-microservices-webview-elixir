defmodule EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadPortsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort

  describe "EnfermedadRepositoryPort" do
    test "defines expected CRUDL and lookup callbacks" do
      callbacks = EnfermedadRepositoryPort.behaviour_info(:callbacks)

      assert {:create, 1} in callbacks
      assert {:get_by_id, 1} in callbacks
      assert {:get_by_nombre, 1} in callbacks
      assert {:list, 1} in callbacks
      assert {:update, 1} in callbacks
      assert {:delete, 1} in callbacks
      assert {:exists_by_nombre?, 1} in callbacks
    end
  end
end
