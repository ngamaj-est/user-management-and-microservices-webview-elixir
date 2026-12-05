defmodule EnfermedadesApp.Domain.Enfermedades.ValueObjects.EnfermedadValueObjectsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Enfermedades.ValueObjects.{
    Medicamentos,
    NombreCientifico,
    NombreEnfermedad,
    Sintomas
  }

  describe "NombreEnfermedad" do
    test "normalizes valid names and enforces 2..100 length" do
      assert {:ok, %NombreEnfermedad{value: "Gripe común"}} =
               NombreEnfermedad.new("  Gripe   común  ")

      assert {:error, :invalid_enfermedad_nombre} = NombreEnfermedad.new("A")

      assert {:error, :invalid_enfermedad_nombre} =
               NombreEnfermedad.new(String.duplicate("a", 101))

      assert {:error, :invalid_enfermedad_nombre} = NombreEnfermedad.new(nil)
    end
  end

  describe "NombreCientifico" do
    test "normalizes valid scientific names and enforces 2..100 length" do
      assert {:ok, %NombreCientifico{value: "SARS-CoV-2"}} = NombreCientifico.new(" SARS-CoV-2 ")
      assert {:error, :invalid_nombre_cientifico} = NombreCientifico.new(" ")
      assert {:error, :invalid_nombre_cientifico} = NombreCientifico.new(123)
    end
  end

  describe "Sintomas" do
    test "accepts comma-separated string or list and splits via to_list/1" do
      assert {:ok, %Sintomas{value: "Fiebre, tos, congestión nasal"} = s1} =
               Sintomas.new("  Fiebre ,  tos , congestión   nasal , Fiebre ")

      assert Sintomas.to_list(s1) == ["Fiebre", "tos", "congestión nasal"]

      assert {:ok, %Sintomas{value: "Fiebre, dolor"}} = Sintomas.new(["Fiebre", " dolor "])
      assert {:error, :invalid_sintomas} = Sintomas.new(" , , ")
      assert {:error, :invalid_sintomas} = Sintomas.new("ab")
      assert {:error, :invalid_sintomas} = Sintomas.new(String.duplicate("a", 501))
    end
  end

  describe "Medicamentos" do
    test "accepts comma-separated string or list and splits via to_list/1" do
      assert {:ok, %Medicamentos{value: "Paracetamol, Loratadina"} = m1} =
               Medicamentos.new(" Paracetamol , Loratadina ")

      assert Medicamentos.to_list(m1) == ["Paracetamol", "Loratadina"]

      assert {:ok, %Medicamentos{value: "Insulina"}} = Medicamentos.new(["Insulina"])
      assert {:error, :invalid_medicamentos} = Medicamentos.new("")
      assert {:error, :invalid_medicamentos} = Medicamentos.new(["Ok", 123])
      assert {:error, :invalid_medicamentos} = Medicamentos.new(String.duplicate("m", 201))
    end
  end
end
