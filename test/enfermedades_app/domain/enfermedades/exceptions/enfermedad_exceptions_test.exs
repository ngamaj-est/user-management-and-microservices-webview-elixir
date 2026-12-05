defmodule EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadExceptionsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.{
    EnfermedadAlreadyExistsException,
    EnfermedadException,
    EnfermedadNotFoundException,
    InvalidEnfermedadDataException,
    UnauthorizedEnfermedadActionException
  }

  describe "EnfermedadNotFoundException" do
    test "builds default and contextual exceptions" do
      default = EnfermedadNotFoundException.exception([])
      assert default.code == :enfermedad_not_found
      assert Exception.message(default) == "Enfermedad not found"

      by_id = EnfermedadNotFoundException.exception(id: 12)
      assert by_id.details == %{enfermedad_id: 12}
      assert Exception.message(by_id) == "Enfermedad with id 12 was not found"

      by_name = EnfermedadNotFoundException.exception(nombre: "COVID-19")
      assert by_name.details == %{nombre: "COVID-19"}
      assert Exception.message(by_name) == "Enfermedad 'COVID-19' was not found"
    end
  end

  describe "EnfermedadAlreadyExistsException" do
    test "builds default and nombre-contextual exceptions" do
      default = EnfermedadAlreadyExistsException.exception([])
      assert default.code == :enfermedad_already_exists
      assert Exception.message(default) == "Enfermedad already exists"

      by_name = EnfermedadAlreadyExistsException.exception(nombre: "Gripe común")
      assert by_name.details == %{nombre: "Gripe común"}
      assert Exception.message(by_name) == "Enfermedad 'Gripe común' already exists"
    end
  end

  describe "InvalidEnfermedadDataException" do
    test "maps all enfermedad validation reasons to structured exceptions" do
      reasons = [
        {:invalid_enfermedad_nombre, :nombre,
         "Enfermedad nombre must be between 2 and 100 characters"},
        {:invalid_nombre_cientifico, :nombre_cientifico,
         "Nombre cientifico must be between 2 and 100 characters"},
        {:invalid_nivel_gravedad, :nivel_gravedad,
         "Nivel gravedad must be one of: Leve, Moderada, Grave, Critica"},
        {:invalid_sintomas, :sintomas, "Sintomas must be between 3 and 500 characters"},
        {:invalid_medicamentos, :medicamentos,
         "Medicamentos must be between 2 and 200 characters"},
        {:invalid_es_contagiosa, :es_contagiosa, "es_contagiosa flag must be a boolean"},
        {:invalid_es_cubierta_por_pos, :es_cubierta_por_pos,
         "es_cubierta_por_pos flag must be a boolean"},
        {:invalid_requiere_incapacidad, :requiere_incapacidad,
         "requiere_incapacidad flag must be a boolean"}
      ]

      for {reason, field, expected_msg} <- reasons do
        exc = InvalidEnfermedadDataException.from_reason(reason)
        assert exc.code == reason
        assert exc.details == %{field: field}
        assert Exception.message(exc) == expected_msg
      end

      assert_raise InvalidEnfermedadDataException,
                   "Nivel gravedad must be one of: Leve, Moderada, Grave, Critica",
                   fn ->
                     raise InvalidEnfermedadDataException, :invalid_nivel_gravedad
                   end
    end
  end

  describe "UnauthorizedEnfermedadActionException" do
    test "builds action and role messages" do
      exc =
        UnauthorizedEnfermedadActionException.exception(
          action: :delete_enfermedad,
          required_role: :admin,
          role: :estudiante
        )

      assert exc.code == :unauthorized_enfermedad_action
      assert Exception.message(exc) == "Enfermedad action delete_enfermedad requires role admin"
    end
  end

  describe "EnfermedadException helpers" do
    test "identifies enfermedad domain exceptions and converts to map" do
      exc = EnfermedadNotFoundException.exception(id: 3)
      assert EnfermedadException.domain_exception?(exc)

      assert EnfermedadException.to_map(exc) == %{
               code: :enfermedad_not_found,
               message: "Enfermedad with id 3 was not found",
               details: %{enfermedad_id: 3}
             }

      refute EnfermedadException.domain_exception?(%RuntimeError{message: "boom"})
    end
  end
end
