defmodule EnfermedadesApp.Application.Enfermedades.Services.EnfermedadApplicationServiceTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO
  }

  alias EnfermedadesApp.Application.Enfermedades.Services.EnfermedadApplicationService
  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadNotFoundException

  defmodule InMemoryEnfermedadRepo do
    @behaviour EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort

    def start_link(_opts), do: Agent.start_link(fn -> %{next_id: 1, items: %{}} end)
    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

    defp repo, do: Process.get(:enf_svc_test_repo)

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
      Agent.get(repo(), fn state ->
        case Map.get(state.items, id) do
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
    def list(_filters) do
      Agent.get(repo(), fn state ->
        {:ok, state.items |> Map.values() |> Enum.sort_by(& &1.id)}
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
      Agent.get_and_update(repo(), fn state ->
        if Map.has_key?(state.items, id) do
          {:ok, %{state | items: Map.delete(state.items, id)}}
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
  end

  setup do
    repo = start_supervised!(InMemoryEnfermedadRepo)
    Process.put(:enf_svc_test_repo, repo)

    deps = [
      enfermedad_repository: InMemoryEnfermedadRepo,
      read_query: nil,
      event_publisher: nil
    ]

    {:ok, deps: deps}
  end

  test "implements EnfermedadCommandPort and EnfermedadQueryPort end-to-end", %{deps: deps} do
    assert {:ok, %EnfermedadResponseDTO{id: 1, nombre: "Gripe comun", nivel_gravedad: :leve}} =
             EnfermedadApplicationService.create_enfermedad(
               %{
                 nombre: "  Gripe   comun ",
                 nombre_cientifico: "Influenza",
                 nivel_gravedad: "Leve",
                 sintomas: ["Fiebre", "Tos"],
                 medicamentos: "Paracetamol, Loratadina",
                 es_contagiosa: true,
                 es_cubierta_por_pos: true,
                 requiere_incapacidad: false
               },
               deps
             )

    assert {:ok, %EnfermedadResponseDTO{id: 1}} =
             EnfermedadApplicationService.get_enfermedad_by_id(1, deps)

    assert {:ok, %EnfermedadResponseDTO{id: 1, nombre: "Gripe comun"}} =
             EnfermedadApplicationService.get_enfermedad_by_nombre("  Gripe comun ", deps)

    assert {:ok, %EnfermedadListResponseDTO{total: 1, items: [%EnfermedadResponseDTO{id: 1}]}} =
             EnfermedadApplicationService.list_enfermedades(%{}, deps)

    assert {:ok, %EnfermedadResponseDTO{nivel_gravedad: :grave, requiere_incapacidad: true}} =
             EnfermedadApplicationService.update_enfermedad(
               1,
               %{nivel_gravedad: "Grave", requiere_incapacidad: true},
               deps
             )

    assert :ok = EnfermedadApplicationService.delete_enfermedad(1, deps)

    assert {:error, %EnfermedadNotFoundException{}} =
             EnfermedadApplicationService.get_enfermedad_by_id(1, deps)
  end
end
