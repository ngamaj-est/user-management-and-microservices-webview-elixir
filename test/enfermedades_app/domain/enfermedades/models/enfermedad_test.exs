defmodule EnfermedadesApp.Domain.Enfermedades.Models.EnfermedadTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.InvalidEnfermedadDataException
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @valid_attrs %{
    nombre: "  Gripe común ",
    nombre_cientifico: " Influenza ",
    nivel_gravedad: "Leve",
    sintomas: "Fiebre, tos, congestión nasal",
    medicamentos: ["Paracetamol", "Loratadina"],
    es_contagiosa: true,
    es_cubierta_por_pos: true,
    requiere_incapacidad: false
  }

  describe "create/1" do
    test "creates enfermedad normalizing text, lists, and defaults" do
      assert {:ok, %Enfermedad{} = enf} = Enfermedad.create(@valid_attrs)

      assert enf.nombre == "Gripe común"
      assert enf.nombre_cientifico == "Influenza"
      assert enf.nivel_gravedad == :leve
      assert enf.sintomas == "Fiebre, tos, congestión nasal"
      assert enf.medicamentos == "Paracetamol, Loratadina"
      assert Enfermedad.contagiosa?(enf)
      assert Enfermedad.cubierta_por_pos?(enf)
      refute Enfermedad.requiere_incapacidad?(enf)
      refute Enfermedad.grave_o_critica?(enf)
      assert Enfermedad.sintomas_list(enf) == ["Fiebre", "tos", "congestión nasal"]
      assert Enfermedad.medicamentos_list(enf) == ["Paracetamol", "Loratadina"]

      minimal =
        Map.drop(@valid_attrs, [:es_contagiosa, :es_cubierta_por_pos, :requiere_incapacidad])

      assert {:ok, %Enfermedad{} = defaulted} = Enfermedad.create(minimal)
      refute defaulted.es_contagiosa
      refute defaulted.es_cubierta_por_pos
      refute defaulted.requiere_incapacidad
    end

    test "returns InvalidEnfermedadDataException on invalid or missing inputs" do
      assert {:error, %InvalidEnfermedadDataException{code: :invalid_enfermedad_nombre}} =
               Enfermedad.create(%{})

      assert {:error, %InvalidEnfermedadDataException{code: :invalid_nivel_gravedad}} =
               Enfermedad.create(%{@valid_attrs | nivel_gravedad: "Extrema"})

      assert {:error, %InvalidEnfermedadDataException{code: :invalid_es_contagiosa}} =
               Enfermedad.create(%{@valid_attrs | es_contagiosa: "true"})

      assert {:error, %InvalidEnfermedadDataException{code: :invalid_enfermedad_data}} =
               Enfermedad.create("invalid")
    end
  end

  describe "update/2" do
    setup do
      {:ok, enf} = Enfermedad.create(Map.put(@valid_attrs, :id, 1))
      {:ok, enf: enf}
    end

    test "updates provided fields including false booleans and preserves omitted fields", %{
      enf: enf
    } do
      assert {:ok, updated} =
               Enfermedad.update(enf, %{
                 nivel_gravedad: "Critica",
                 es_contagiosa: false,
                 requiere_incapacidad: true
               })

      assert updated.nombre == "Gripe común"
      assert updated.nivel_gravedad == :critica
      refute updated.es_contagiosa
      assert updated.requiere_incapacidad
      assert Enfermedad.grave_o_critica?(updated)
    end

    test "rejects explicit nil values and non-map updates", %{enf: enf} do
      assert {:error, %InvalidEnfermedadDataException{code: :invalid_enfermedad_nombre}} =
               Enfermedad.update(enf, %{nombre: nil})

      assert {:error, %InvalidEnfermedadDataException{code: :invalid_es_cubierta_por_pos}} =
               Enfermedad.update(enf, %{es_cubierta_por_pos: nil})

      assert {:error, %InvalidEnfermedadDataException{code: :invalid_enfermedad_data}} =
               Enfermedad.update(enf, :invalid)
    end
  end
end
