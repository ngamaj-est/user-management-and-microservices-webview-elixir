defmodule EnfermedadesApp.Repo.Migrations.CreateInitialTables do
  use Ecto.Migration

  def change do
    create table(:roles) do
      add :name, :string, size: 50, null: false
    end

    create unique_index(:roles, [:name])

    create table(:users) do
      add :name, :string, size: 100, null: false
      add :email, :string, size: 150, null: false
      add :password, :string, size: 255, null: false
      add :status, :string, size: 20, null: false, default: "active"
      add :role_id, references(:roles, on_delete: :restrict), null: false

      timestamps(inserted_at: :created_at, type: :utc_datetime)
    end

    create unique_index(:users, [:email])
    create index(:users, [:role_id])

    create table(:enfermedades) do
      add :nombre, :string, size: 100, null: false
      add :nombre_cientifico, :string, size: 100, null: false
      add :nivel_gravedad, :string, size: 20, null: false
      add :sintomas, :string, size: 500, null: false
      add :medicamentos, :string, size: 200, null: false
      add :es_contagiosa, :boolean, null: false, default: false
      add :es_cubierta_por_pos, :boolean, null: false, default: false
      add :requiere_incapacidad, :boolean, null: false, default: false

      timestamps(inserted_at: :created_at, type: :utc_datetime)
    end

    create unique_index(:enfermedades, [:nombre])

    execute(
      "ALTER TABLE enfermedades ADD CONSTRAINT check_nivel_gravedad CHECK (nivel_gravedad IN ('Leve', 'Moderada', 'Grave', 'Critica'))",
      "ALTER TABLE enfermedades DROP CONSTRAINT check_nivel_gravedad"
    )
  end
end
