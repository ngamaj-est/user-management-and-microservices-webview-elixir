defmodule EnfermedadesApp.Application.Enfermedades.EnfermedadCQRSTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Enfermedades.Commands.{
    CreateEnfermedadCommand,
    DeleteEnfermedadCommand,
    UpdateEnfermedadCommand
  }

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO,
    ListEnfermedadesQueryDTO
  }

  alias EnfermedadesApp.Application.Enfermedades.Queries.{
    GetEnfermedadByIdQuery,
    GetEnfermedadByNombreQuery,
    ListEnfermedadesQuery
  }

  alias EnfermedadesApp.Domain.Enfermedades.Events.{
    EnfermedadCreatedEvent,
    EnfermedadDeletedEvent,
    EnfermedadUpdatedEvent
  }

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.{
    EnfermedadAlreadyExistsException,
    EnfermedadNotFoundException,
    InvalidEnfermedadDataException
  }

  defmodule InMemoryEnfermedadRepo do
    @behaviour EnfermedadesApp.Domain.Enfermedades.Ports.EnfermedadRepositoryPort

    def start_link(_opts), do: Agent.start_link(fn -> %{next_id: 1, items: %{}} end)
    def child_spec(opts), do: %{id: __MODULE__, start: {__MODULE__, :start_link, [opts]}}

    defp repo, do: Process.get(:enf_cqrs_repo)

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

    defp filter_search(items, nil), do: items

    defp filter_search(items, search) do
      term = String.downcase(search)

      Enum.filter(items, fn item ->
        String.contains?(String.downcase(item.nombre), term) or
          String.contains?(String.downcase(item.nombre_cientifico), term)
      end)
    end
  end

  defmodule RecordingPublisher do
    @behaviour EnfermedadesApp.Application.Enfermedades.Ports.Out.EnfermedadEventPublisherPort

    @impl true
    def publish(event) do
      send(Process.get(:enf_cqrs_test_pid), {:published_event, event})
      :ok
    end

    @impl true
    def publish_all(events) do
      Enum.each(events, &publish/1)
      :ok
    end
  end

  defmodule FakeReadQuery do
    @behaviour EnfermedadesApp.Application.Enfermedades.Ports.Out.EnfermedadReadQueryPort

    @impl true
    def list_paginated(query_dto) do
      filters = ListEnfermedadesQueryDTO.to_filters(query_dto)
      {:ok, items} = InMemoryEnfermedadRepo.list(filters)

      {:ok, all} =
        InMemoryEnfermedadRepo.list(%{offset: 0, limit: 10_000, search: query_dto.search})

      {:ok, %{items: items, total: length(all)}}
    end

    @impl true
    def count(filters) do
      {:ok, all} = InMemoryEnfermedadRepo.list(Map.put(Map.new(filters), :limit, 10_000))
      {:ok, length(all)}
    end
  end

  setup do
    Process.put(:enf_cqrs_test_pid, self())
    repo = start_supervised!(InMemoryEnfermedadRepo)
    Process.put(:enf_cqrs_repo, repo)

    deps = [
      enfermedad_repository: InMemoryEnfermedadRepo,
      event_publisher: RecordingPublisher,
      read_query: FakeReadQuery
    ]

    {:ok, deps: deps}
  end

  describe "CreateEnfermedadCommand" do
    test "creates enfermedad, checks unique nombre, and emits EnfermedadCreatedEvent", %{
      deps: deps
    } do
      params = %{
        "nombre" => "  Gripe   común ",
        "nombre_cientifico" => "Influenza",
        "nivel_gravedad" => "Leve",
        "sintomas" => "Fiebre, tos",
        "medicamentos" => "Paracetamol",
        "es_contagiosa" => true
      }

      assert {:ok, %EnfermedadResponseDTO{} = created} =
               CreateEnfermedadCommand.execute(params, deps)

      assert created.id == 1
      assert created.nombre == "Gripe común"
      assert created.nivel_gravedad == :leve
      assert_receive {:published_event, %EnfermedadCreatedEvent{enfermedad_id: 1}}

      assert {:error, %EnfermedadAlreadyExistsException{code: :enfermedad_already_exists}} =
               CreateEnfermedadCommand.execute(params, deps)

      assert {:error, %InvalidEnfermedadDataException{code: :invalid_enfermedad_nombre}} =
               CreateEnfermedadCommand.execute(%{params | "nombre" => "X"}, deps)
    end
  end

  describe "UpdateEnfermedadCommand and DeleteEnfermedadCommand" do
    test "updates enfermedad, guards unique nombre, and deletes", %{deps: deps} do
      {:ok, enf1} =
        CreateEnfermedadCommand.execute(
          %{
            nombre: "Gripe común",
            nombre_cientifico: "Influenza",
            nivel_gravedad: "Leve",
            sintomas: "Fiebre, tos",
            medicamentos: "Paracetamol"
          },
          deps
        )

      {:ok, _enf2} =
        CreateEnfermedadCommand.execute(
          %{
            nombre: "COVID-19",
            nombre_cientifico: "SARS-CoV-2",
            nivel_gravedad: "Grave",
            sintomas: "Fiebre, tos seca",
            medicamentos: "Oxígeno"
          },
          deps
        )

      assert {:error, %EnfermedadAlreadyExistsException{}} =
               UpdateEnfermedadCommand.execute(enf1.id, %{nombre: "COVID-19"}, deps)

      assert {:ok, %EnfermedadResponseDTO{} = updated} =
               UpdateEnfermedadCommand.execute(
                 enf1.id,
                 %{"nivel_gravedad" => "Moderada", "requiere_incapacidad" => true},
                 deps
               )

      assert updated.nivel_gravedad == :moderada
      assert updated.requiere_incapacidad

      assert_receive {:published_event,
                      %EnfermedadUpdatedEvent{enfermedad_id: 1, changed_fields: changed}}

      assert Enum.sort(changed) == [:nivel_gravedad, :requiere_incapacidad]

      assert :ok = DeleteEnfermedadCommand.execute(enf1.id, deps)
      assert_receive {:published_event, %EnfermedadDeletedEvent{enfermedad_id: 1}}

      assert {:error, %EnfermedadNotFoundException{}} =
               GetEnfermedadByIdQuery.execute(enf1.id, deps)
    end
  end

  describe "Enfermedades Queries" do
    test "retrieves by id, nombre, and paginated list", %{deps: deps} do
      {:ok, _} =
        CreateEnfermedadCommand.execute(
          %{
            nombre: "Gripe común",
            nombre_cientifico: "Influenza",
            nivel_gravedad: "Leve",
            sintomas: "Fiebre, tos",
            medicamentos: "Paracetamol"
          },
          deps
        )

      {:ok, _} =
        CreateEnfermedadCommand.execute(
          %{
            nombre: "COVID-19",
            nombre_cientifico: "SARS-CoV-2",
            nivel_gravedad: "Grave",
            sintomas: "Fiebre, tos seca",
            medicamentos: "Oxígeno"
          },
          deps
        )

      assert {:ok, %EnfermedadResponseDTO{nombre: "Gripe común"}} =
               GetEnfermedadByIdQuery.execute(1, deps)

      assert {:ok, %EnfermedadResponseDTO{id: 2}} =
               GetEnfermedadByNombreQuery.execute("  COVID-19 ", deps)

      assert {:error, %InvalidEnfermedadDataException{code: :invalid_enfermedad_nombre}} =
               GetEnfermedadByNombreQuery.execute("X", deps)

      assert {:ok, %EnfermedadListResponseDTO{items: [item], total: 2, page: 1, per_page: 1}} =
               ListEnfermedadesQuery.execute(%{"page" => "1", "per_page" => "1"}, deps)

      assert item.id == 1

      assert {:ok, %EnfermedadListResponseDTO{items: [matched], total: 1}} =
               ListEnfermedadesQuery.execute(%{"search" => "sars"}, deps)

      assert matched.nombre == "COVID-19"
    end
  end
end
