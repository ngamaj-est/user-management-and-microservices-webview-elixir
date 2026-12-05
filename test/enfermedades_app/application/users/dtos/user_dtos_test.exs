defmodule EnfermedadesApp.Application.Users.DTOs.UserDTOsTest do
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

  alias EnfermedadesApp.Domain.Users.Models.User

  @valid_hash "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890"

  setup do
    now = ~U[2026-12-04 12:00:00Z]

    {:ok, user} =
      User.create(%{
        id: 1,
        name: "Ana Perez",
        email: "ana@example.com",
        password_hash: @valid_hash,
        role: :admin,
        created_at: now,
        updated_at: now
      })

    {:ok, user: user, now: now}
  end

  describe "CreateUserDTO" do
    test "maps string and atom params and parses numeric role_id" do
      dto =
        CreateUserDTO.from_params(%{
          "name" => "Ana",
          "email" => "ana@example.com",
          "password" => "secret123",
          "role_id" => "1",
          "unknown_key" => "ignored"
        })

      assert dto.name == "Ana"
      assert dto.email == "ana@example.com"
      assert dto.password == "secret123"
      assert dto.role_id == 1

      assert %CreateUserDTO{name: nil} = CreateUserDTO.from_params(nil)
    end
  end

  describe "UpdateUserDTO" do
    test "tracks provided fields including explicit nil and excludes password from domain attrs" do
      dto =
        UpdateUserDTO.from_params(%{
          "name" => nil,
          "role_id" => "3",
          "password" => "newpass123"
        })

      assert dto.provided_fields == [:name, :password, :role_id]
      assert UpdateUserDTO.to_domain_attrs(dto) == %{name: nil, role_id: 3}

      direct = %UpdateUserDTO{name: "Updated"}
      assert UpdateUserDTO.to_domain_attrs(direct) == %{name: "Updated"}
    end
  end

  describe "ListUsersQueryDTO" do
    test "normalizes blank filters and bounds pagination" do
      dto =
        ListUsersQueryDTO.from_params(%{
          "status" => "  ",
          "role" => "admin",
          "role_id" => "2",
          "search" => "  ana ",
          "page" => "-3",
          "per_page" => "500"
        })

      assert dto.status == nil
      assert dto.role == "admin"
      assert dto.role_id == 2
      assert dto.search == "ana"
      assert dto.page == 1
      assert dto.per_page == 100

      assert ListUsersQueryDTO.to_filters(dto) == %{
               role: "admin",
               role_id: 2,
               search: "ana",
               page: 1,
               per_page: 100,
               limit: 100,
               offset: 0
             }
    end
  end

  describe "ChangePasswordDTO and LoginUserDTO" do
    test "maps credential and password change params" do
      cp =
        ChangePasswordDTO.from_params(%{"current_password" => "old", "new_password" => "new123"})

      assert cp.current_password == "old"
      assert cp.new_password == "new123"

      login = LoginUserDTO.from_params(%{email: "ana@example.com", password: "secret"})
      assert login.email == "ana@example.com"
      assert login.password == "secret"
    end
  end

  describe "Response DTOs" do
    test "UserResponseDTO omits password_hash and encodes cleanly to JSON", %{
      user: user,
      now: now
    } do
      dto = UserResponseDTO.from_domain(user)

      assert dto.id == 1
      assert dto.name == "Ana Perez"
      assert dto.email == "ana@example.com"
      assert dto.role == :admin
      assert dto.role_id == 1
      assert dto.role_label == "Admin"
      assert dto.status == :active
      assert dto.status_label == "Active"
      assert dto.created_at == now
      refute Map.has_key?(UserResponseDTO.to_map(dto), :password_hash)

      assert {:ok, json} = Jason.encode(dto)
      decoded = Jason.decode!(json)
      assert decoded["email"] == "ana@example.com"
      refute Map.has_key?(decoded, "password_hash")
    end

    test "UserListResponseDTO and AuthUserResponseDTO serialize properly", %{user: user} do
      list_dto = UserListResponseDTO.from_domain([user], page: 2, per_page: 10, total: 15)
      assert length(list_dto.items) == 1
      assert list_dto.page == 2
      assert list_dto.per_page == 10
      assert list_dto.total == 15
      assert {:ok, _} = Jason.encode(list_dto)

      auth_dto = AuthUserResponseDTO.from_domain(user, "jwt.token.value")
      assert auth_dto.token == "jwt.token.value"
      assert auth_dto.token_type == "Bearer"
      assert auth_dto.user.email == "ana@example.com"
      assert {:ok, _} = Jason.encode(auth_dto)
    end
  end
end
