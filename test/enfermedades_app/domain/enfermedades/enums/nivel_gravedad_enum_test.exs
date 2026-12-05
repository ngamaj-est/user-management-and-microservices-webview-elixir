defmodule EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnumTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum

  test "exposes enum values and labels matching DB constraint" do
    assert NivelGravedadEnum.values() == [:leve, :moderada, :grave, :critica]
    assert NivelGravedadEnum.labels() == ["Leve", "Moderada", "Grave", "Critica"]

    assert NivelGravedadEnum.label(NivelGravedadEnum.leve()) == "Leve"
    assert NivelGravedadEnum.label(NivelGravedadEnum.moderada()) == "Moderada"
    assert NivelGravedadEnum.label(NivelGravedadEnum.grave()) == "Grave"
    assert NivelGravedadEnum.label(NivelGravedadEnum.critica()) == "Critica"
  end

  test "parses atoms and case-insensitive strings and rejects invalid values" do
    assert {:ok, :leve} = NivelGravedadEnum.parse(:leve)
    assert {:ok, :moderada} = NivelGravedadEnum.parse(" Moderada ")
    assert {:ok, :grave} = NivelGravedadEnum.parse("GRAVE")
    assert {:ok, :critica} = NivelGravedadEnum.parse("Critica")
    assert {:ok, :critica} = NivelGravedadEnum.parse("crítica")

    assert {:error, :invalid_nivel_gravedad} = NivelGravedadEnum.parse("extrema")
    assert {:error, :invalid_nivel_gravedad} = NivelGravedadEnum.parse(nil)
    assert {:error, :invalid_nivel_gravedad} = NivelGravedadEnum.parse(123)
  end
end
