defmodule EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.EnfermedadPostgresPersistenceTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.{
    EnfermedadAlreadyExistsException,
    InvalidEnfermedadDataException
  }

  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.EnfermedadPostgresAdapter

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Mappers.EnfermedadPersistenceMapper

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.EnfermedadSchema

  describe "EnfermedadSchema" do
    test "validates fields matching SQL constraints" do
      valid =
        EnfermedadSchema.changeset(%EnfermedadSchema{}, %{
          nombre: "Gripe comun",
          nombre_cientifico: "Influenza",
          nivel_gravedad: "Leve",
          sintomas: "Fiebre, tos, congestion nasal",
          medicamentos: "Paracetamol, Loratadina",
          es_contagiosa: true,
          es_cubierta_por_pos: true,
          requiere_incapacidad: false
        })

      assert valid.valid?

      invalid =
        EnfermedadSchema.changeset(%EnfermedadSchema{}, %{
          nombre: "A",
          nombre_cientifico: "B",
          nivel_gravedad: "Extrema",
          sintomas: "ab",
          medicamentos: "x"
        })

      refute invalid.valid?
      assert Keyword.has_key?(invalid.errors, :nombre)
      assert Keyword.has_key?(invalid.errors, :nombre_cientifico)
      assert Keyword.has_key?(invalid.errors, :nivel_gravedad)
      assert Keyword.has_key?(invalid.errors, :sintomas)
      assert Keyword.has_key?(invalid.errors, :medicamentos)
    end
  end

  describe "EnfermedadPersistenceMapper" do
    test "maps between Enfermedad domain entity and EnfermedadSchema" do
      now = ~U[2026-12-05 12:00:00Z]

      {:ok, enfermedad} =
        Enfermedad.create(%{
          id: 7,
          nombre: "COVID-19",
          nombre_cientifico: "SARS-CoV-2",
          nivel_gravedad: :grave,
          sintomas: "Fiebre, tos seca, dificultad respiratoria",
          medicamentos: "Paracetamol, Oxigeno suplementario",
          es_contagiosa: true,
          es_cubierta_por_pos: true,
          requiere_incapacidad: true,
          created_at: now,
          updated_at: now
        })

      attrs = EnfermedadPersistenceMapper.to_schema_attrs(enfermedad)

      assert attrs == %{
               nombre: "COVID-19",
               nombre_cientifico: "SARS-CoV-2",
               nivel_gravedad: "Grave",
               sintomas: "Fiebre, tos seca, dificultad respiratoria",
               medicamentos: "Paracetamol, Oxigeno suplementario",
               es_contagiosa: true,
               es_cubierta_por_pos: true,
               requiere_incapacidad: true
             }

      schema = %EnfermedadSchema{
        id: 7,
        nombre: "COVID-19",
        nombre_cientifico: "SARS-CoV-2",
        nivel_gravedad: "Grave",
        sintomas: "Fiebre, tos seca, dificultad respiratoria",
        medicamentos: "Paracetamol, Oxigeno suplementario",
        es_contagiosa: true,
        es_cubierta_por_pos: true,
        requiere_incapacidad: true,
        created_at: now,
        updated_at: now
      }

      assert EnfermedadPersistenceMapper.to_domain(schema) == enfermedad
    end

    test "translates unique nombre and validation changeset errors to domain exceptions" do
      unique_cs =
        %EnfermedadSchema{}
        |> EnfermedadSchema.changeset(%{
          nombre: "Dengue",
          nombre_cientifico: "Flavivirus dengue",
          nivel_gravedad: "Grave",
          sintomas: "Fiebre alta, dolor muscular",
          medicamentos: "Acetaminofen"
        })
        |> Ecto.Changeset.add_error(:nombre, "has already been taken", constraint: :unique)

      assert %EnfermedadAlreadyExistsException{
               code: :enfermedad_already_exists,
               details: %{nombre: "Dengue"}
             } = EnfermedadPersistenceMapper.changeset_error_to_domain(unique_cs)

      invalid_level_cs =
        EnfermedadSchema.changeset(%EnfermedadSchema{}, %{
          nombre: "Dengue",
          nombre_cientifico: "Flavivirus dengue",
          nivel_gravedad: "Desconocida",
          sintomas: "Fiebre alta, dolor muscular",
          medicamentos: "Acetaminofen"
        })

      assert %InvalidEnfermedadDataException{code: :invalid_nivel_gravedad} =
               EnfermedadPersistenceMapper.changeset_error_to_domain(invalid_level_cs)
    end
  end

  describe "EnfermedadPostgresAdapter.build_filtered_query/1" do
    test "builds composable Ecto queries for gravedad, boolean flags, and search" do
      query =
        EnfermedadPostgresAdapter.build_filtered_query(%{
          nivel_gravedad: :grave,
          es_contagiosa: true,
          es_cubierta_por_pos: false,
          requiere_incapacidad: "true",
          search: "100%_fiebre"
        })

      assert %Ecto.Query{wheres: wheres} = query
      assert length(wheres) == 5

      invalid_level_query =
        EnfermedadPostgresAdapter.build_filtered_query(%{nivel_gravedad: "desconocida"})

      assert %Ecto.Query{wheres: [%Ecto.Query.BooleanExpr{expr: false}]} = invalid_level_query
    end

    test "verifies behaviour contracts and invalid ID/name fallbacks" do
      assert {:error, %{code: :enfermedad_not_found}} =
               EnfermedadPostgresAdapter.get_by_id("not-an-id")

      assert {:error, %{code: :enfermedad_not_found}} =
               EnfermedadPostgresAdapter.get_by_id(-5)

      assert {:error, %{code: :enfermedad_not_found}} =
               EnfermedadPostgresAdapter.get_by_nombre(nil)

      refute EnfermedadPostgresAdapter.exists_by_nombre?(123)
    end
  end
end
