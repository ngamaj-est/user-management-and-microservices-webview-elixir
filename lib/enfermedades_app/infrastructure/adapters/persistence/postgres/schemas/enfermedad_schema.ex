defmodule EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.EnfermedadSchema do
  @moduledoc """
  Ecto schema mapping the `enfermedades` PostgreSQL table.
  """

  use Ecto.Schema

  import Ecto.Changeset

  alias EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum

  @type t :: %__MODULE__{
          id: integer() | nil,
          nombre: String.t() | nil,
          nombre_cientifico: String.t() | nil,
          nivel_gravedad: String.t() | nil,
          sintomas: String.t() | nil,
          medicamentos: String.t() | nil,
          es_contagiosa: boolean(),
          es_cubierta_por_pos: boolean(),
          requiere_incapacidad: boolean(),
          created_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "enfermedades" do
    field :nombre, :string
    field :nombre_cientifico, :string
    field :nivel_gravedad, :string
    field :sintomas, :string
    field :medicamentos, :string
    field :es_contagiosa, :boolean, default: false
    field :es_cubierta_por_pos, :boolean, default: false
    field :requiere_incapacidad, :boolean, default: false

    timestamps(inserted_at: :created_at, updated_at: :updated_at, type: :utc_datetime)
  end

  @required_text_fields [
    :nombre,
    :nombre_cientifico,
    :nivel_gravedad,
    :sintomas,
    :medicamentos
  ]
  @boolean_fields [:es_contagiosa, :es_cubierta_por_pos, :requiere_incapacidad]
  @valid_levels NivelGravedadEnum.labels()

  @doc """
  Builds a changeset for inserting or updating an enfermedad record.
  """
  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(enfermedad, attrs) do
    enfermedad
    |> cast(attrs, @required_text_fields ++ @boolean_fields)
    |> validate_required(@required_text_fields ++ @boolean_fields)
    |> validate_length(:nombre, min: 2, max: 100)
    |> validate_length(:nombre_cientifico, min: 2, max: 100)
    |> validate_inclusion(:nivel_gravedad, @valid_levels)
    |> validate_length(:sintomas, min: 3, max: 500)
    |> validate_length(:medicamentos, min: 2, max: 200)
    |> unique_constraint(:nombre)
    |> unique_constraint(:nombre, name: :enfermedades_nombre_key)
    |> check_constraint(:nivel_gravedad, name: :check_nivel_gravedad)
  end
end
