defmodule EnfermedadesApp.Domain.Users.Exceptions.UserExceptionsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Users.Exceptions.{
    InvalidUserCredentialsException,
    InvalidUserDataException,
    UnauthorizedUserActionException,
    UserAlreadyExistsException,
    UserException,
    UserInactiveException,
    UserNotFoundException
  }

  describe "UserNotFoundException" do
    test "builds default and contextual exceptions" do
      default = UserNotFoundException.exception([])
      assert default.code == :user_not_found
      assert Exception.message(default) == "User not found"
      assert default.details == %{}

      by_id = UserNotFoundException.exception(id: 42)
      assert by_id.details == %{user_id: 42}
      assert Exception.message(by_id) == "User with id 42 was not found"

      by_email = UserNotFoundException.exception(email: "ana@example.com")
      assert by_email.details == %{email: "ana@example.com"}
      assert Exception.message(by_email) == "User with email ana@example.com was not found"

      custom = UserNotFoundException.exception("Missing user")
      assert Exception.message(custom) == "Missing user"
    end

    test "can be raised and rescued" do
      assert_raise UserNotFoundException, "User with id 7 was not found", fn ->
        raise UserNotFoundException, id: 7
      end
    end
  end

  describe "UserAlreadyExistsException" do
    test "builds default and email-contextual exceptions" do
      default = UserAlreadyExistsException.exception([])
      assert default.code == :user_already_exists
      assert Exception.message(default) == "User already exists"

      by_email = UserAlreadyExistsException.exception(email: "admin@crud.com")
      assert by_email.details == %{email: "admin@crud.com"}
      assert Exception.message(by_email) == "User with email admin@crud.com already exists"
    end
  end

  describe "InvalidUserDataException" do
    test "maps all domain validation reasons to structured exceptions" do
      reasons = [
        {:invalid_user_name, :name, "User name must be a string with at least 3 characters"},
        {:invalid_user_email, :email, "User email format is invalid"},
        {:invalid_user_password, :password, "User password must be at least 6 characters long"},
        {:invalid_password_hash, :password_hash, "User password hash is invalid"},
        {:invalid_user_role, :role, "User role is invalid"},
        {:invalid_user_status, :status, "User status is invalid"}
      ]

      for {reason, field, expected_msg} <- reasons do
        exc = InvalidUserDataException.from_reason(reason)
        assert exc.code == reason
        assert exc.details == %{field: field}
        assert Exception.message(exc) == expected_msg
      end
    end

    test "supports raising by atom reason and custom field/value details" do
      assert_raise InvalidUserDataException, "User email format is invalid", fn ->
        raise InvalidUserDataException, :invalid_user_email
      end

      exc = InvalidUserDataException.from_reason(:invalid_user_email, value: "bad-email")
      assert exc.code == :invalid_user_email
      assert exc.details == %{field: :email, value: "bad-email"}

      generic = InvalidUserDataException.exception(field: :name)
      assert generic.code == :invalid_user_data
      assert Exception.message(generic) == "Invalid value for user field: name"
    end
  end

  describe "InvalidUserCredentialsException" do
    test "keeps message generic even when email context is attached" do
      exc = InvalidUserCredentialsException.exception(email: "user@example.com")
      assert exc.code == :invalid_user_credentials
      assert exc.details == %{email: "user@example.com"}
      assert Exception.message(exc) == "Invalid email or password"
    end
  end

  describe "UserInactiveException" do
    test "builds contextual messages for inactive users" do
      by_email = UserInactiveException.exception(email: "user@example.com")
      assert by_email.code == :user_inactive
      assert Exception.message(by_email) == "User account for user@example.com is inactive"

      by_id = UserInactiveException.exception(user_id: 9)
      assert Exception.message(by_id) == "User account 9 is inactive"
    end
  end

  describe "UnauthorizedUserActionException" do
    test "builds action and role messages" do
      with_role =
        UnauthorizedUserActionException.exception(
          action: :delete_user,
          required_role: :admin,
          role: :user
        )

      assert with_role.code == :unauthorized_user_action
      assert with_role.details == %{action: :delete_user, required_role: :admin, role: :user}
      assert Exception.message(with_role) == "Action delete_user requires role admin"

      action_only = UnauthorizedUserActionException.exception(action: :update_role)

      assert Exception.message(action_only) ==
               "User is not authorized to perform action: update_role"
    end
  end

  describe "UserException helpers" do
    test "identifies user domain exceptions and serializes to map" do
      exc = UserNotFoundException.exception(id: 1)
      assert UserException.domain_exception?(exc)

      assert UserException.to_map(exc) == %{
               code: :user_not_found,
               message: "User with id 1 was not found",
               details: %{user_id: 1}
             }

      refute UserException.domain_exception?(%RuntimeError{message: "boom"})
      refute UserException.domain_exception?(:not_an_exception)
    end
  end
end
