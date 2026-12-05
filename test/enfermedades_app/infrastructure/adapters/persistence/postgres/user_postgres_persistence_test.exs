defmodule EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.UserPostgresPersistenceTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Users.Exceptions.{
    InvalidUserDataException,
    UserAlreadyExistsException
  }

  alias EnfermedadesApp.Domain.Users.Models.User

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Mappers.UserPersistenceMapper

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.{
    RoleSchema,
    UserSchema
  }

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.UserPostgresAdapter

  @valid_hash "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890"

  describe "RoleSchema" do
    test "validates role name presence and length" do
      valid = RoleSchema.changeset(%RoleSchema{}, %{name: "Admin"})
      assert valid.valid?

      invalid = RoleSchema.changeset(%RoleSchema{}, %{name: "A"})
      refute invalid.valid?
    end
  end

  describe "UserSchema" do
    test "validates fields matching SQL constraints" do
      valid =
        UserSchema.changeset(%UserSchema{}, %{
          name: "Ana Perez",
          email: "ana@example.com",
          password: @valid_hash,
          status: "active",
          role_id: 2
        })

      assert valid.valid?

      invalid =
        UserSchema.changeset(%UserSchema{}, %{
          name: "An",
          email: "ana@example.com",
          password: "short",
          status: "pending",
          role_id: 2
        })

      refute invalid.valid?
      assert Keyword.has_key?(invalid.errors, :name)
      assert Keyword.has_key?(invalid.errors, :password)
      assert Keyword.has_key?(invalid.errors, :status)
    end
  end

  describe "UserPersistenceMapper" do
    test "maps between User domain entity and UserSchema" do
      now = ~U[2026-12-04 12:00:00Z]

      {:ok, user} =
        User.create(%{
          id: 5,
          name: "Ana Perez",
          email: "ana@example.com",
          password_hash: @valid_hash,
          role: :admin,
          status: :active,
          created_at: now,
          updated_at: now
        })

      attrs = UserPersistenceMapper.to_schema_attrs(user)

      assert attrs == %{
               name: "Ana Perez",
               email: "ana@example.com",
               password: @valid_hash,
               status: "active",
               role_id: 1
             }

      schema = %UserSchema{
        id: 5,
        name: "Ana Perez",
        email: "ana@example.com",
        password: @valid_hash,
        status: "active",
        role_id: 1,
        role: %RoleSchema{id: 1, name: "Admin"},
        created_at: now,
        updated_at: now
      }

      assert UserPersistenceMapper.to_domain(schema) == user
    end

    test "translates unique email and validation changeset errors to domain exceptions" do
      unique_cs =
        %UserSchema{}
        |> UserSchema.changeset(%{
          name: "Ana Perez",
          email: "ana@example.com",
          password: @valid_hash,
          status: "active",
          role_id: 2
        })
        |> Ecto.Changeset.add_error(:email, "has already been taken", constraint: :unique)

      assert %UserAlreadyExistsException{
               code: :user_already_exists,
               details: %{email: "ana@example.com"}
             } =
               UserPersistenceMapper.changeset_error_to_domain(unique_cs)

      invalid_name_cs =
        UserSchema.changeset(%UserSchema{}, %{
          name: "An",
          email: "ana@example.com",
          password: @valid_hash,
          status: "active",
          role_id: 2
        })

      assert %InvalidUserDataException{code: :invalid_user_name} =
               UserPersistenceMapper.changeset_error_to_domain(invalid_name_cs)
    end
  end

  describe "UserPostgresAdapter.build_filtered_query/1" do
    test "builds Ecto queries for status, role, and search filters" do
      query =
        UserPostgresAdapter.build_filtered_query(%{
          status: "active",
          role: "admin",
          search: "50%_ana"
        })

      assert %Ecto.Query{wheres: wheres} = query
      assert length(wheres) == 3

      invalid_role_query = UserPostgresAdapter.build_filtered_query(%{role: "unknown_role"})
      assert %Ecto.Query{wheres: [%Ecto.Query.BooleanExpr{expr: false}]} = invalid_role_query
    end
  end
end
