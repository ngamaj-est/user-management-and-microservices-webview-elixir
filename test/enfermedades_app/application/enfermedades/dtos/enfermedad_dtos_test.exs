defmodule EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadDTOsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    CreateEnfermedadDTO,
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO,
    ListEnfermedadesQueryDTO,
    UpdateEnfermedadDTO
  }

  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  setup do
    now = ~U[2026-12-05 16:00:00Z]

    {:ok, enfermedad} =
      Enfermedad.create(%{
        id: 1,
        nombre: "COVID-19",
        nombre_cientifico: "SARS-CoV-2",
        nivel_gravedad: "Grave",
        sintomas: "Fiebre, tos seca",
        medicamentos: "Paracetamol, Oxígeno suplementario",
        es_contagiosa: true,
        es_cubierta_por_pos: true,
        requiere_incapacidad: true,
        created_at: now,
        updated_at: now
      })

    {:ok, enfermedad: enfermedad, now: now}
  end

  describe "CreateEnfermedadDTO" do
    test "maps string and atom params ignoring unknown keys" do
      dto =
        CreateEnfermedadDTO.from_params(%{
          "nombre" => "Gripe común",
          "nombre_cientifico" => "Influenza",
          "nivel_gravedad" => "Leve",
          "sintomas" => "Fiebre, tos",
          "medicamentos" => "Paracetamol",
          "es_contagiosa" => true,
          "ignored" => "value"
        })

      assert dto.nombre == "Gripe común"
      assert dto.nivel_gravedad == "Leve"
      assert dto.es_contagiosa == true
      assert %CreateEnfermedadDTO{nombre: nil} = CreateEnfermedadDTO.from_params(nil)
    end
  end

  describe "UpdateEnfermedadDTO" do
    test "tracks provided fields including explicit nil and false" do
      dto =
        UpdateEnfermedadDTO.from_params(%{
          "nombre" => nil,
          "es_contagiosa" => false,
          "nivel_gravedad" => "Critica"
        })

      assert dto.provided_fields == [:nombre, :nivel_gravedad, :es_contagiosa]

      assert UpdateEnfermedadDTO.to_domain_attrs(dto) == %{
               nombre: nil,
               nivel_gravedad: "Critica",
               es_contagiosa: false
             }

      direct = %UpdateEnfermedadDTO{es_cubierta_por_pos: false}
      assert UpdateEnfermedadDTO.to_domain_attrs(direct) == %{es_cubierta_por_pos: false}
    end
  end

  describe "ListEnfermedadesQueryDTO" do
    test "normalizes filters, booleans, and bounded pagination" do
      dto =
        ListEnfermedadesQueryDTO.from_params(%{
          "nivel_gravedad" => " Grave ",
          "es_contagiosa" => "true",
          "es_cubierta_por_pos" => "false",
          "requiere_incapacidad" => "1",
          "search" => "  covid ",
          "page" => "0",
          "per_page" => "250"
        })

      assert dto.nivel_gravedad == "Grave"
      assert dto.es_contagiosa == true
      assert dto.es_cubierta_por_pos == false
      assert dto.requiere_incapacidad == true
      assert dto.search == "covid"
      assert dto.page == 1
      assert dto.per_page == 100

      assert ListEnfermedadesQueryDTO.to_filters(dto) == %{
               nivel_gravedad: "Grave",
               es_contagiosa: true,
               es_cubierta_por_pos: false,
               requiere_incapacidad: true,
               search: "covid",
               page: 1,
               per_page: 100,
               limit: 100,
               offset: 0
             }
    end
  end

  describe "Response DTOs" do
    test "EnfermedadResponseDTO and EnfermedadListResponseDTO encode to JSON", %{
      enfermedad: enfermedad,
      now: now
    } do
      dto = EnfermedadResponseDTO.from_domain(enfermedad)

      assert dto.id == 1
      assert dto.nivel_gravedad == :grave
      assert dto.nivel_gravedad_label == "Grave"
      assert dto.sintomas_list == ["Fiebre", "tos seca"]
      assert dto.medicamentos_list == ["Paracetamol", "Oxígeno suplementario"]
      assert dto.created_at == now

      assert {:ok, json} = Jason.encode(dto)
      decoded = Jason.decode!(json)
      assert decoded["nombre"] == "COVID-19"
      assert decoded["nivel_gravedad_label"] == "Grave"

      list_dto =
        EnfermedadListResponseDTO.from_domain([enfermedad], page: 1, per_page: 10, total: 1)

      assert list_dto.total == 1
      assert length(EnfermedadListResponseDTO.to_map(list_dto).items) == 1
      assert {:ok, _} = Jason.encode(list_dto)
    end
  end
end
