defmodule EnfermedadesApp.Application.Enfermedades.Mappers.EnfermedadMappersTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    CreateEnfermedadDTO,
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO,
    ListEnfermedadesQueryDTO,
    UpdateEnfermedadDTO
  }

  alias EnfermedadesApp.Application.Enfermedades.Mappers.{
    EnfermedadEventMapper,
    EnfermedadMapper
  }

  alias EnfermedadesApp.Domain.Enfermedades.Events.{
    EnfermedadCreatedEvent,
    EnfermedadDeletedEvent,
    EnfermedadUpdatedEvent
  }

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.InvalidEnfermedadDataException
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  setup do
    {:ok, enfermedad} =
      Enfermedad.create(%{
        id: 10,
        nombre: "Dengue",
        nombre_cientifico: "Flavivirus dengue",
        nivel_gravedad: :grave,
        sintomas: "Fiebre alta, dolor muscular",
        medicamentos: "Acetaminofen, hidratacion",
        es_contagiosa: false,
        es_cubierta_por_pos: true,
        requiere_incapacidad: true
      })

    {:ok, enfermedad: enfermedad}
  end

  describe "EnfermedadMapper" do
    test "maps input params -> DTO -> Domain -> Response DTO", %{enfermedad: enfermedad} do
      create_dto =
        EnfermedadMapper.to_create_dto(%{
          "nombre" => "Gripe Estacional",
          "nombre_cientifico" => "Orthomyxoviridae influenza",
          "nivel_gravedad" => "Leve",
          "sintomas" => ["Fiebre", "Tos"],
          "medicamentos" => ["Paracetamol"],
          "es_contagiosa" => true,
          "es_cubierta_por_pos" => true,
          "requiere_incapacidad" => false
        })

      assert %CreateEnfermedadDTO{nombre: "Gripe Estacional"} = create_dto

      assert {:ok, %Enfermedad{} = domain_enfermedad} = EnfermedadMapper.to_domain(create_dto)
      assert domain_enfermedad.nivel_gravedad == :leve
      assert domain_enfermedad.sintomas == "Fiebre, Tos"
      assert domain_enfermedad.es_contagiosa == true

      update_dto =
        EnfermedadMapper.to_update_dto(%{
          "nivel_gravedad" => "critica",
          "es_cubierta_por_pos" => false
        })

      assert %UpdateEnfermedadDTO{nivel_gravedad: "critica", es_cubierta_por_pos: false} =
               update_dto

      assert {:ok, updated} = EnfermedadMapper.apply_update(enfermedad, update_dto)
      assert updated.nivel_gravedad == :critica
      assert updated.es_cubierta_por_pos == false
      assert updated.nombre == "Dengue"

      query_dto =
        EnfermedadMapper.to_list_query_dto(%{
          "nivel_gravedad" => "grave",
          "es_cubierta_por_pos" => "true",
          "page" => "2",
          "per_page" => "5"
        })

      assert %ListEnfermedadesQueryDTO{
               nivel_gravedad: "grave",
               es_cubierta_por_pos: true,
               page: 2,
               per_page: 5
             } = query_dto

      assert %{limit: 5, offset: 5, es_cubierta_por_pos: true} =
               EnfermedadMapper.to_list_filters(query_dto)

      response = EnfermedadMapper.to_response(enfermedad)

      assert %EnfermedadResponseDTO{
               id: 10,
               nivel_gravedad: :grave,
               nivel_gravedad_label: "Grave",
               sintomas_list: ["Fiebre alta", "dolor muscular"]
             } = response

      assert EnfermedadMapper.to_map(response)[:nombre] == "Dengue"

      assert [%EnfermedadResponseDTO{id: 10}] = EnfermedadMapper.to_response_list([enfermedad])

      list_response =
        EnfermedadMapper.to_list_response([enfermedad], page: 1, per_page: 10, total: 1)

      assert %EnfermedadListResponseDTO{total: 1} = list_response
      assert length(EnfermedadMapper.to_map(list_response).items) == 1
    end

    test "returns InvalidEnfermedadDataException when CreateEnfermedadDTO has invalid data" do
      invalid_dto = EnfermedadMapper.to_create_dto(%{"nombre" => ""})
      assert {:error, %InvalidEnfermedadDataException{}} = EnfermedadMapper.to_domain(invalid_dto)
    end
  end

  describe "EnfermedadEventMapper" do
    test "maps Enfermedad entities to domain events and serialized envelopes", %{
      enfermedad: enfermedad
    } do
      created = EnfermedadEventMapper.to_created_event(enfermedad)
      assert %EnfermedadCreatedEvent{enfermedad_id: 10, nombre: "Dengue"} = created

      {:ok, updated_enfermedad} = Enfermedad.update(enfermedad, %{nivel_gravedad: :critica})

      updated =
        EnfermedadEventMapper.to_updated_event(updated_enfermedad,
          previous_enfermedad: enfermedad
        )

      assert %EnfermedadUpdatedEvent{changed_fields: [:nivel_gravedad]} = updated

      assert %EnfermedadDeletedEvent{enfermedad_id: 10} =
               EnfermedadEventMapper.to_deleted_event(enfermedad)

      envelope = EnfermedadEventMapper.to_map(created)
      assert envelope.event_type == "enfermedad.created"
      assert envelope.aggregate_type == "enfermedad"
      assert envelope.aggregate_id == 10
      assert envelope.payload.nombre == "Dengue"
    end
  end
end
