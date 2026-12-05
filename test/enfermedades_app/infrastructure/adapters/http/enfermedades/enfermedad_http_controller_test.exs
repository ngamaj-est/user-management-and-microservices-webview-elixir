defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.EnfermedadHttpControllerTest do
  use ExUnit.Case, async: true

  import Phoenix.ConnTest
  import Plug.Conn

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadNotFoundException

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.Controllers.EnfermedadController
  alias EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.Mappers.EnfermedadHttpMapper

  defmodule InMemoryEnfermedadRepo do
    @behaviour EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort

    def start_link(_opts), do: Agent.start_link(fn -> %{next_id: 1, items: %{}} end)
    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

    defp repo, do: Process.get(:enf_http_test_repo)

    @impl true
    def create(enfermedad) do
      Agent.get_and_update(repo(), fn state ->
        id = enfermedad.id || state.next_id
        saved = %{enfermedad | id: id}

        {{:ok, saved},
         %{state | next_id: max(state.next_id, id + 1), items: Map.put(state.items, id, saved)}}
      end)
    end

    @impl true
    def get_by_id(id) do
      parsed = parse_id(id)

      Agent.get(repo(), fn state ->
        case Map.get(state.items, parsed) do
          nil -> {:error, EnfermedadNotFoundException.exception(id: id)}
          item -> {:ok, item}
        end
      end)
    end

    @impl true
    def get_by_nombre(nombre) do
      Agent.get(repo(), fn state ->
        case Enum.find(Map.values(state.items), &(&1.nombre == nombre)) do
          nil -> {:error, EnfermedadNotFoundException.exception(nombre: nombre)}
          item -> {:ok, item}
        end
      end)
    end

    @impl true
    def list(filters) do
      Agent.get(repo(), fn state ->
        items =
          state.items
          |> Map.values()
          |> Enum.sort_by(& &1.id)
          |> filter_search(Map.get(filters, :search))

        offset = Map.get(filters, :offset, 0)
        limit = Map.get(filters, :limit, 20)
        {:ok, items |> Enum.drop(offset) |> Enum.take(limit)}
      end)
    end

    @impl true
    def update(enfermedad) do
      Agent.get_and_update(repo(), fn state ->
        if Map.has_key?(state.items, enfermedad.id) do
          {{:ok, enfermedad}, %{state | items: Map.put(state.items, enfermedad.id, enfermedad)}}
        else
          {{:error, EnfermedadNotFoundException.exception(id: enfermedad.id)}, state}
        end
      end)
    end

    @impl true
    def delete(id) do
      parsed = parse_id(id)

      Agent.get_and_update(repo(), fn state ->
        if Map.has_key?(state.items, parsed) do
          {:ok, %{state | items: Map.delete(state.items, parsed)}}
        else
          {{:error, EnfermedadNotFoundException.exception(id: id)}, state}
        end
      end)
    end

    @impl true
    def exists_by_nombre?(nombre) do
      Agent.get(repo(), fn state ->
        Enum.any?(Map.values(state.items), &(&1.nombre == nombre))
      end)
    end

    defp parse_id(id) when is_integer(id), do: id

    defp parse_id(id) when is_binary(id) do
      case Integer.parse(id) do
        {int, ""} -> int
        _ -> id
      end
    end

    defp parse_id(id), do: id

    defp filter_search(items, nil), do: items

    defp filter_search(items, search) do
      term = String.downcase(search)

      Enum.filter(items, fn item ->
        String.contains?(String.downcase(item.nombre), term) or
          String.contains?(String.downcase(item.nombre_cientifico), term)
      end)
    end
  end

  setup do
    repo = start_supervised!(InMemoryEnfermedadRepo)
    Process.put(:enf_http_test_repo, repo)

    deps = [
      enfermedad_repository: InMemoryEnfermedadRepo,
      read_query: nil,
      event_publisher: nil
    ]

    conn =
      build_conn()
      |> put_req_header("accept", "application/json")
      |> assign(:enfermedad_deps, deps)

    {:ok, conn: conn}
  end

  describe "EnfermedadHttpMapper" do
    test "extracts nested or flat body params and maps error responses" do
      assert EnfermedadHttpMapper.extract_body_params(%{
               "enfermedad" => %{"nombre" => "Gripe"}
             }) == %{"nombre" => "Gripe"}

      assert EnfermedadHttpMapper.extract_body_params(%{"id" => "1", "nombre" => "Gripe"}) == %{
               "nombre" => "Gripe"
             }

      {status, err_dto} =
        EnfermedadHttpMapper.to_error_response(EnfermedadNotFoundException.exception(id: 9))

      assert status == 404
      assert err_dto.error.code == :enfermedad_not_found
    end
  end

  describe "EnfermedadController CRUDL" do
    test "creates, lists, shows by id and nombre, updates, and deletes enfermedades", %{
      conn: conn
    } do
      # Create (201)
      create_conn =
        EnfermedadController.create(conn, %{
          "nombre" => "  Gripe   comun ",
          "nombre_cientifico" => "Influenza",
          "nivel_gravedad" => "Leve",
          "sintomas" => ["Fiebre", "Tos"],
          "medicamentos" => "Paracetamol, Loratadina",
          "es_contagiosa" => true,
          "es_cubierta_por_pos" => true,
          "requiere_incapacidad" => false
        })

      assert create_conn.status == 201
      created_body = Jason.decode!(create_conn.resp_body)
      assert created_body["data"]["id"] == 1
      assert created_body["data"]["nombre"] == "Gripe comun"
      assert created_body["data"]["nivel_gravedad"] == "leve"
      assert created_body["data"]["nivel_gravedad_label"] == "Leve"

      # Duplicate nombre -> 409 Conflict
      dup_conn =
        EnfermedadController.create(conn, %{
          "nombre" => "Gripe comun",
          "nombre_cientifico" => "Influenza B",
          "nivel_gravedad" => "Leve",
          "sintomas" => "Fiebre",
          "medicamentos" => "Paracetamol"
        })

      assert dup_conn.status == 409

      assert Jason.decode!(dup_conn.resp_body)["error"]["code"] ==
               "enfermedad_already_exists"

      # Invalid data -> 422 Unprocessable Entity
      invalid_conn =
        EnfermedadController.create(conn, %{
          "nombre" => "X",
          "nombre_cientifico" => "Influenza",
          "nivel_gravedad" => "Leve",
          "sintomas" => "Fiebre, tos",
          "medicamentos" => "Paracetamol"
        })

      assert invalid_conn.status == 422

      assert Jason.decode!(invalid_conn.resp_body)["error"]["code"] ==
               "invalid_enfermedad_nombre"

      # List (200)
      list_conn = EnfermedadController.index(conn, %{"page" => "1", "per_page" => "10"})
      assert list_conn.status == 200
      list_body = Jason.decode!(list_conn.resp_body)
      assert length(list_body["data"]) == 1
      assert list_body["meta"]["total"] == 1

      # Show by ID (200 and 404)
      show_conn = EnfermedadController.show(conn, %{"id" => "1"})
      assert show_conn.status == 200
      assert Jason.decode!(show_conn.resp_body)["data"]["nombre"] == "Gripe comun"

      not_found_conn = EnfermedadController.show(conn, %{"id" => "999"})
      assert not_found_conn.status == 404

      # Show by nombre (200 and 404)
      by_name_conn = EnfermedadController.show_by_nombre(conn, %{"nombre" => "Gripe comun"})
      assert by_name_conn.status == 200
      assert Jason.decode!(by_name_conn.resp_body)["data"]["id"] == 1

      missing_name_conn =
        EnfermedadController.show_by_nombre(conn, %{"nombre" => "Enfermedad Inexistente"})

      assert missing_name_conn.status == 404

      # Update (200)
      update_conn =
        EnfermedadController.update(conn, %{
          "id" => "1",
          "nivel_gravedad" => "Grave",
          "requiere_incapacidad" => true
        })

      assert update_conn.status == 200
      updated_body = Jason.decode!(update_conn.resp_body)
      assert updated_body["data"]["nivel_gravedad"] == "grave"
      assert updated_body["data"]["nivel_gravedad_label"] == "Grave"
      assert updated_body["data"]["requiere_incapacidad"] == true

      # Delete (204) and confirm subsequent lookup is 404
      del_conn = EnfermedadController.delete(conn, %{"id" => "1"})
      assert del_conn.status == 204
      assert del_conn.resp_body == ""

      after_delete_conn = EnfermedadController.show(conn, %{"id" => "1"})
      assert after_delete_conn.status == 404
    end
  end
end
