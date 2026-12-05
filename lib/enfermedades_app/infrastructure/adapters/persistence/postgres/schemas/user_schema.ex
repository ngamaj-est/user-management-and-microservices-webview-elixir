defmodule EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.UserSchema do
  @moduledoc """
  Ecto schema mapping the `users` PostgreSQL table.
  """

  use Ecto.Schema

  import Ecto.Changeset

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.RoleSchema

  @type t :: %__MODULE__{
          id: integer() | nil,
          name: String.t() | nil,
          email: String.t() | nil,
          password: String.t() | nil,
          status: String.t() | nil,
          role_id: integer() | nil,
          role: RoleSchema.t() | Ecto.Association.NotLoaded.t() | nil,
          created_at: DateTime.t() | nil,
          updated_at: DateTime.t() | nil
        }

  schema "users" do
    field :name, :string
    field :email, :string
    field :password, :string
    field :status, :string, default: "active"

    belongs_to :role, RoleSchema, foreign_key: :role_id

    timestamps(inserted_at: :created_at, updated_at: :updated_at, type: :utc_datetime)
  end

  @required_fields [:name, :email, :password, :status, :role_id]
  @valid_statuses ["active", "inactive"]

  @doc """
  Builds a changeset for inserting or updating a user record.
  """
  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(user, attrs) do
    user
    |> cast(attrs, @required_fields)
    |> validate_required(@required_fields)
    |> validate_length(:name, min: 3, max: 100)
    |> validate_length(:email, max: 150)
    |> validate_length(:password, min: 11, max: 255)
    |> validate_inclusion(:status, @valid_statuses)
    |> unique_constraint(:email)
    |> unique_constraint(:email, name: :users_email_key)
    |> foreign_key_constraint(:role_id)
  end
end
