defmodule EnfermedadesApp.Domain.Enfermedades.Events.EnfermedadEventsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Enfermedades.Events.{
    EnfermedadCreatedEvent,
    EnfermedadDeletedEvent,
    EnfermedadEvent,
    EnfermedadUpdatedEvent
  }

  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  setup do
    {:ok, enfermedad} =
      Enfermedad.create(%{
        id: 10,
        nombre: "Gripe común",
        nombre_cientifico: "Influenza",
        nivel_gravedad: "Leve",
        sintomas: "Fiebre, tos",
        medicamentos: "Paracetamol",
        es_contagiosa: true,
        es_cubierta_por_pos: true,
        requiere_incapacidad: false
      })

    {:ok, enfermedad: enfermedad}
  end

  describe "EnfermedadCreatedEvent" do
    test "creates event from Enfermedad with metadata and envelope", %{enfermedad: enfermedad} do
      occurred_at = ~U[2026-12-05 10:00:00Z]

      event =
        EnfermedadCreatedEvent.new(enfermedad,
          event_id: "evt-enf-1",
          occurred_at: occurred_at
        )

      assert event.event_type == "enfermedad.created"
      assert event.enfermedad_id == 10
      assert event.nombre == "Gripe común"
      assert event.nivel_gravedad == :leve
      assert EnfermedadEvent.domain_event?(event)

      envelope = EnfermedadEvent.to_map(event)
      assert envelope.aggregate_type == "enfermedad"
      assert envelope.aggregate_id == 10
      assert envelope.payload.nombre == "Gripe común"
    end
  end

  describe "EnfermedadUpdatedEvent" do
    test "computes changed_fields and filters/deduplicates explicit fields", %{
      enfermedad: enfermedad
    } do
      {:ok, updated} =
        Enfermedad.update(enfermedad, %{nivel_gravedad: "Grave", requiere_incapacidad: true})

      event = EnfermedadUpdatedEvent.new(updated, previous_enfermedad: enfermedad)
      assert Enum.sort(event.changed_fields) == [:nivel_gravedad, :requiere_incapacidad]

      filtered =
        EnfermedadUpdatedEvent.new(enfermedad,
          changed_fields: [:nombre, :nombre, :unknown_field]
        )

      assert filtered.changed_fields == [:nombre]

      map_diff =
        EnfermedadUpdatedEvent.new(%{id: 10, es_contagiosa: false},
          previous_enfermedad: enfermedad
        )

      assert map_diff.enfermedad_id == 10
      assert map_diff.changed_fields == [:es_contagiosa]
    end
  end

  describe "EnfermedadDeletedEvent" do
    test "creates event from struct, id, or keyword list", %{enfermedad: enfermedad} do
      from_struct = EnfermedadDeletedEvent.new(enfermedad)
      assert from_struct.event_type == "enfermedad.deleted"
      assert from_struct.enfermedad_id == 10
      assert from_struct.nombre == "Gripe común"

      from_id = EnfermedadDeletedEvent.new(55)
      assert from_id.enfermedad_id == 55
      assert from_id.nombre == nil

      from_kw = EnfermedadDeletedEvent.new(id: 77, nombre: "Varicela")
      assert from_kw.enfermedad_id == 77
      assert from_kw.nombre == "Varicela"

      sanitized = EnfermedadDeletedEvent.new(1, event_id: "", occurred_at: "bad")
      assert sanitized.event_id != ""
      assert %DateTime{} = sanitized.occurred_at
      assert EnfermedadEvent.domain_event?(sanitized)
    end
  end
end
