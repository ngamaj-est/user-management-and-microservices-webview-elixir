defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.UserHttpDTOsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Application.Users.DTOs.{
    AuthUserResponseDTO,
    ChangePasswordDTO,
    CreateUserDTO,
    ListUsersQueryDTO,
    LoginUserDTO,
    UpdateUserDTO,
    UserListResponseDTO,
    UserResponseDTO
  }

  alias EnfermedadesApp.Domain.Users.Exceptions.{
    InvalidUserCredentialsException,
    InvalidUserDataException,
    UnauthorizedUserActionException,
    UserAlreadyExistsException,
    UserInactiveException,
    UserNotFoundException
  }

  alias EnfermedadesApp.Domain.Users.Models.User

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.{
    AuthHttpResponseDTO,
    ChangePasswordRequestDTO,
    CreateUserRequestDTO,
    ListUsersRequestDTO,
    LoginUserRequestDTO,
    UpdateUserRequestDTO,
    UserErrorHttpResponseDTO,
    UserHttpDTO,
    UserHttpResponseDTO,
    UserListHttpResponseDTO
  }

  @valid_hash "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890"

  setup do
    {:ok, user} =
      User.create(%{
        id: 1,
        name: "Ana Perez",
        email: "ana@example.com",
        password_hash: @valid_hash,
        role: :admin
      })

    {:ok, user: user}
  end

  describe "OpenApiSpex schemas" do
    test "all HTTP DTOs define OpenApiSpex schemas" do
      modules = [
        CreateUserRequestDTO,
        UpdateUserRequestDTO,
        ListUsersRequestDTO,
        ChangePasswordRequestDTO,
        LoginUserRequestDTO,
        UserHttpDTO,
        UserHttpResponseDTO,
        UserListHttpResponseDTO,
        AuthHttpResponseDTO,
        UserErrorHttpResponseDTO
      ]

      for mod <- modules do
        assert %OpenApiSpex.Schema{} = mod.schema()
      end
    end
  end

  describe "Request DTO conversions" do
    test "converts request DTO structs and raw maps to Application DTOs" do
      create_req = %CreateUserRequestDTO{
        name: "Ana",
        email: "ana@example.com",
        password: "secret123",
        role_id: 2
      }

      assert %CreateUserDTO{name: "Ana", role_id: 2} =
               CreateUserRequestDTO.to_application_dto(create_req)

      assert %CreateUserDTO{name: "Bob"} =
               CreateUserRequestDTO.to_application_dto(%{"name" => "Bob"})

      update_req = %UpdateUserRequestDTO{name: "Ana Maria"}
      update_app_dto = UpdateUserRequestDTO.to_application_dto(update_req)
      assert %UpdateUserDTO{} = update_app_dto
      assert UpdateUserDTO.to_domain_attrs(update_app_dto) == %{name: "Ana Maria"}

      raw_nil_update = UpdateUserRequestDTO.to_application_dto(%{"name" => nil})
      assert UpdateUserDTO.to_domain_attrs(raw_nil_update) == %{name: nil}

      list_req = %ListUsersRequestDTO{page: 2, per_page: 10, search: "ana"}

      assert %ListUsersQueryDTO{page: 2, per_page: 10, search: "ana"} =
               ListUsersRequestDTO.to_application_dto(list_req)

      cp_req = %ChangePasswordRequestDTO{current_password: "old", new_password: "new123"}

      assert %ChangePasswordDTO{current_password: "old", new_password: "new123"} =
               ChangePasswordRequestDTO.to_application_dto(cp_req)

      login_req = %LoginUserRequestDTO{email: "ana@example.com", password: "secret"}

      assert %LoginUserDTO{email: "ana@example.com", password: "secret"} =
               LoginUserRequestDTO.to_application_dto(login_req)
    end
  end

  describe "Response DTO conversions and JSON encoding" do
    test "maps single, paginated list, and auth responses to JSON", %{user: user} do
      user_app_dto = UserResponseDTO.from_domain(user)
      single = UserHttpResponseDTO.from_application(user_app_dto)

      assert %UserHttpResponseDTO{data: %UserHttpDTO{id: 1, role_label: "Admin"}} = single
      assert {:ok, json} = Jason.encode(single)
      decoded = Jason.decode!(json)
      assert decoded["data"]["email"] == "ana@example.com"
      refute Map.has_key?(decoded["data"], "password_hash")

      list_app_dto = UserListResponseDTO.from_domain([user], page: 1, per_page: 10, total: 25)
      list_http = UserListHttpResponseDTO.from_application(list_app_dto)

      assert list_http.meta == %{page: 1, per_page: 10, total: 25, total_pages: 3}
      assert {:ok, _} = Jason.encode(list_http)

      auth_app_dto = AuthUserResponseDTO.from_domain(user, "jwt.token")
      auth_http = AuthHttpResponseDTO.from_application(auth_app_dto)

      assert auth_http.data.token == "jwt.token"
      assert auth_http.data.token_type == "Bearer"
      assert {:ok, _} = Jason.encode(auth_http)
    end
  end

  describe "UserErrorHttpResponseDTO" do
    test "maps User domain exceptions to HTTP status codes and JSON error payloads" do
      cases = [
        {UserNotFoundException.exception(id: 1), 404, :user_not_found},
        {UserAlreadyExistsException.exception(email: "a@b.com"), 409, :user_already_exists},
        {InvalidUserDataException.from_reason(:invalid_user_email), 422, :invalid_user_email},
        {InvalidUserCredentialsException.exception([]), 401, :invalid_user_credentials},
        {UserInactiveException.exception(id: 1), 403, :user_inactive},
        {UnauthorizedUserActionException.exception(action: :delete), 403,
         :unauthorized_user_action},
        {:unexpected, 500, :internal_server_error}
      ]

      for {err, expected_status, expected_code} <- cases do
        assert UserErrorHttpResponseDTO.http_status(err) == expected_status
        dto = UserErrorHttpResponseDTO.from_error(err)
        assert dto.error.code == expected_code
        assert {:ok, _} = Jason.encode(dto)
      end
    end
  end
end
