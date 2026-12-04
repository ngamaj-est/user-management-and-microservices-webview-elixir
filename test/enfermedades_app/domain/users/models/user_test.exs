defmodule EnfermedadesApp.Domain.Users.Models.UserTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Users.Exceptions.{
    InvalidUserDataException,
    UnauthorizedUserActionException,
    UserInactiveException
  }

  alias EnfermedadesApp.Domain.Users.Models.User

  @valid_hash "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890"

  describe "create/1" do
    test "creates user with defaults and normalizes name and email" do
      assert {:ok, %User{} = user} =
               User.create(%{
                 name: "  Ana Perez  ",
                 email: "  ANA@Example.COM ",
                 password_hash: @valid_hash
               })

      assert user.name == "Ana Perez"
      assert user.email == "ana@example.com"
      assert user.password_hash == @valid_hash
      assert user.role == :user
      assert user.status == :active
    end

    test "supports role_id, explicit status, id, and timestamps" do
      now = DateTime.utc_now()

      assert {:ok, %User{} = user} =
               User.create(%{
                 id: 10,
                 name: "Admin User",
                 email: "admin@crud.com",
                 password_hash: @valid_hash,
                 role_id: 1,
                 status: "inactive",
                 created_at: now,
                 updated_at: now
               })

      assert user.id == 10
      assert user.role == :admin
      assert user.status == :inactive
      assert user.created_at == now
      assert user.updated_at == now
    end

    test "returns InvalidUserDataException instead of crashing when keys are missing or invalid" do
      assert {:error, %InvalidUserDataException{code: :invalid_user_name}} = User.create(%{})

      assert {:error, %InvalidUserDataException{code: :invalid_user_email}} =
               User.create(%{name: "Ana", password_hash: @valid_hash})

      assert {:error, %InvalidUserDataException{code: :invalid_password_hash}} =
               User.create(%{name: "Ana", email: "ana@example.com"})

      assert {:error, %InvalidUserDataException{code: :invalid_user_role}} =
               User.create(%{
                 name: "Ana",
                 email: "ana@example.com",
                 password_hash: @valid_hash,
                 role: false
               })

      assert {:error, %InvalidUserDataException{code: :invalid_user_data}} =
               User.create("invalid")
    end

    test "enforces schema length bounds for name, email, and password hash" do
      long_name = String.duplicate("a", 101)
      long_email = String.duplicate("a", 140) <> "@example.com"
      long_hash = String.duplicate("x", 256)

      assert {:error, %InvalidUserDataException{code: :invalid_user_name}} =
               User.create(%{
                 name: long_name,
                 email: "ana@example.com",
                 password_hash: @valid_hash
               })

      assert {:error, %InvalidUserDataException{code: :invalid_user_email}} =
               User.create(%{name: "Ana", email: long_email, password_hash: @valid_hash})

      assert {:error, %InvalidUserDataException{code: :invalid_password_hash}} =
               User.create(%{name: "Ana", email: "ana@example.com", password_hash: long_hash})

      assert {:error, %InvalidUserDataException{code: :invalid_password_hash}} =
               User.create(%{
                 name: "Ana",
                 email: "ana@example.com",
                 password_hash: "            "
               })
    end
  end

  describe "update/2" do
    setup do
      {:ok, user} =
        User.create(%{
          id: 1,
          name: "Ana Perez",
          email: "ana@example.com",
          password_hash: @valid_hash,
          role: :user
        })

      {:ok, user: user}
    end

    test "updates provided fields and preserves omitted fields", %{user: user} do
      assert {:ok, updated} =
               User.update(user, %{
                 name: "  Ana Maria  ",
                 role: "estudiante",
                 status: :inactive
               })

      assert updated.name == "Ana Maria"
      assert updated.email == "ana@example.com"
      assert updated.role == :estudiante
      assert updated.status == :inactive
      assert updated.password_hash == @valid_hash
    end

    test "rejects explicit nil or false values instead of silently keeping old values", %{
      user: user
    } do
      assert {:error, %InvalidUserDataException{code: :invalid_user_name}} =
               User.update(user, %{name: nil})

      assert {:error, %InvalidUserDataException{code: :invalid_user_email}} =
               User.update(user, %{email: nil})

      assert {:error, %InvalidUserDataException{code: :invalid_user_role}} =
               User.update(user, %{role: false})

      assert {:error, %InvalidUserDataException{code: :invalid_user_status}} =
               User.update(user, %{status: nil})
    end

    test "falls back to role_id when role is nil in update and rejects non-map attrs", %{
      user: user
    } do
      assert {:ok, updated} = User.update(user, %{role: nil, role_id: 1})
      assert updated.role == :admin

      assert {:error, %InvalidUserDataException{code: :invalid_user_role}} =
               User.update(user, %{role: nil})

      assert {:error, %InvalidUserDataException{code: :invalid_user_data}} =
               User.update(user, :invalid)
    end
  end

  describe "lifecycle and guard helpers" do
    test "change_password, activate, deactivate, ensure_active, and ensure_admin" do
      {:ok, user} =
        User.create(%{
          id: 5,
          name: "Regular User",
          email: "user@example.com",
          password_hash: @valid_hash,
          role: :user
        })

      assert :ok = User.ensure_active(user)

      assert {:error, %UnauthorizedUserActionException{code: :unauthorized_user_action}} =
               User.ensure_admin(user, action: :delete_user)

      inactive = User.deactivate(user)
      refute User.active?(inactive)

      assert {:error, %UserInactiveException{code: :user_inactive}} =
               User.ensure_active(inactive)

      reactivated = User.activate(inactive)
      assert User.active?(reactivated)

      new_hash = "$2b$12$newValidHashString1234567890"
      assert {:ok, updated} = User.change_password(reactivated, new_hash)
      assert updated.password_hash == new_hash

      assert {:error, %InvalidUserDataException{code: :invalid_password_hash}} =
               User.change_password(reactivated, "short")
    end
  end
end
