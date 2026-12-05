defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.EnfermedadHttpDTOsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    CreateEnfermedadDTO,
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO,
    ListEnfermedadesQueryDTO,
    UpdateEnfermedadDTO
  }

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.{
    EnfermedadAlreadyExistsException,
    EnfermedadNotFoundException,
    InvalidEnfermedadDataException,
    UnauthorizedEnfermedadActionException
  }

  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.{
    CreateEnfermedadRequestDTO,
    EnfermedadErrorHttpResponseDTO,
    EnfermedadHttpDTO,
    EnfermedadHttpResponseDTO,
    EnfermedadListHttpResponseDTO,
    ListEnfermedadesRequestDTO,
    UpdateEnfermedadRequestDTO
  }

  setup do
    {:ok, enfermedad} =
      Enfermedad.create(%{
        id: 1,
        nombre: "Gripe comun",
        nombre_cientifico: "Influenza",
        nivel_gravedad: :leve,
        sintomas: "Fiebre, tos, congestion nasal",
        medicamentos: "Paracetamol, Loratadina",
        es_contagiosa: true,
        es_cubierta_por_pos: true,
        requiere_incapacidad: false
      })

    {:ok, enfermedad: enfermedad}
  end

  describe "OpenApiSpex schemas" do
    test "all Enfermedad HTTP DTOs define OpenApiSpex schemas" do
      modules = [
        CreateEnfermedadRequestDTO,
        UpdateEnfermedadRequestDTO,
        ListEnfermedadesRequestDTO,
        EnfermedadHttpDTO,
        EnfermedadHttpResponseDTO,
        EnfermedadListHttpResponseDTO,
        EnfermedadErrorHttpResponseDTO
      ]

      for mod <- modules do
        assert %OpenApiSpex.Schema{} = mod.schema()
      end
    end
  end

  describe "Request DTO conversions" do
    test "converts request DTO structs and raw maps to Application DTOs" do
      create_req = %CreateEnfermedadRequestDTO{
        nombre: "Dengue",
        nombre_cientifico: "Flavivirus dengue",
        nivel_gravedad: "Grave",
        sintomas: "Fiebre alta, dolor muscular",
        medicamentos: "Acetaminofen",
        es_contagiosa: false,
        es_cubierta_por_pos: true,
        requiere_incapacidad: true
      }

      assert %CreateEnfermedadDTO{
               nombre: "Dengue",
               nivel_gravedad: "Grave",
               requiere_incapacidad: true
             } = CreateEnfermedadRequestDTO.to_application_dto(create_req)

      assert %CreateEnfermedadDTO{nombre: "Varicela"} =
               CreateEnfermedadRequestDTO.to_application_dto(%{"nombre" => "Varicela"})

      update_req = %UpdateEnfermedadRequestDTO{nivel_gravedad: "Critica"}
      update_app_dto = UpdateEnfermedadRequestDTO.to_application_dto(update_req)
      assert %UpdateEnfermedadDTO{} = update_app_dto
      assert UpdateEnfermedadDTO.to_domain_attrs(update_app_dto) == %{nivel_gravedad: "Critica"}

      raw_nil_update = UpdateEnfermedadRequestDTO.to_application_dto(%{"nombre" => nil})
      assert UpdateEnfermedadDTO.to_domain_attrs(raw_nil_update) == %{nombre: nil}

      list_req = %ListEnfermedadesRequestDTO{
        nivel_gravedad: "Grave",
        es_contagiosa: true,
        page: 2,
        per_page: 10,
        search: "fiebre"
      }

      assert %ListEnfermedadesQueryDTO{
               nivel_gravedad: "Grave",
               es_contagiosa: true,
               page: 2,
               per_page: 10,
               search: "fiebre"
             } = ListEnfermedadesRequestDTO.to_application_dto(list_req)
    end
  end

  describe "Response DTO conversions and JSON encoding" do
    test "maps single and paginated list responses to JSON", %{enfermedad: enfermedad} do
      app_dto = EnfermedadResponseDTO.from_domain(enfermedad)
      single = EnfermedadHttpResponseDTO.from_application(app_dto)

      assert %EnfermedadHttpResponseDTO{
               data: %EnfermedadHttpDTO{
                 id: 1,
                 nombre: "Gripe comun",
                 nivel_gravedad_label: "Leve",
                 es_contagiosa: true
               }
             } = single

      assert {:ok, json} = Jason.encode(single)
      decoded = Jason.decode!(json)
      assert decoded["data"]["nombre"] == "Gripe comun"
      assert decoded["data"]["sintomas_list"] == ["Fiebre", "tos", "congestion nasal"]

      list_app_dto =
        EnfermedadListResponseDTO.from_domain([enfermedad], page: 1, per_page: 10, total: 25)

      list_http = EnfermedadListHttpResponseDTO.from_application(list_app_dto)

      assert list_http.meta == %{page: 1, per_page: 10, total: 25, total_pages: 3}
      assert {:ok, _} = Jason.encode(list_http)
    end
  end

  describe "EnfermedadErrorHttpResponseDTO" do
    test "maps Enfermedad domain exceptions to HTTP status codes and JSON error payloads" do
      cases = [
        {EnfermedadNotFoundException.exception(id: 1), 404, :enfermedad_not_found},
        {EnfermedadAlreadyExistsException.exception(nombre: "Dengue"), 409,
         :enfermedad_already_exists},
        {InvalidEnfermedadDataException.from_reason(:invalid_nivel_gravedad), 422,
         :invalid_nivel_gravedad},
        {UnauthorizedEnfermedadActionException.exception(action: :delete_enfermedad), 403,
         :unauthorized_enfermedad_action},
        {:unexpected, 500, :internal_server_error}
      ]

      for {err, expected_status, expected_code} <- cases do
        assert EnfermedadErrorHttpResponseDTO.http_status(err) == expected_status
        dto = EnfermedadErrorHttpResponseDTO.from_error(err)
        assert dto.error.code == expected_code
        assert {:ok, _} = Jason.encode(dto)
      end
    end
  end
end
