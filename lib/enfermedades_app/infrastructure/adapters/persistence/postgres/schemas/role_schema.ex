defmodule EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.RoleSchema do
  @moduledoc """
  Ecto schema mapping the `roles` PostgreSQL table.
  """

  use Ecto.Schema

  import Ecto.Changeset

  @type t :: %__MODULE__{
          id: integer() | nil,
          name: String.t() | nil
        }

  schema "roles" do
    field :name, :string
  end

  @doc """
  Builds a changeset for a role record.
  """
  @spec changeset(t(), map()) :: Ecto.Changeset.t()
  def changeset(role, attrs) do
    role
    |> cast(attrs, [:name])
    |> validate_required([:name])
    |> validate_length(:name, min: 2, max: 50)
    |> unique_constraint(:name)
  end
end
