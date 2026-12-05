defmodule EnfermedadesApp.Application.Users.Mappers.UserMappersTest do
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

  alias EnfermedadesApp.Application.Users.Mappers.{
    UserAuthMapper,
    UserEventMapper,
    UserMapper
  }

  alias EnfermedadesApp.Domain.Users.Events.{
    UserActivatedEvent,
    UserCreatedEvent,
    UserDeactivatedEvent,
    UserDeletedEvent,
    UserPasswordChangedEvent,
    UserUpdatedEvent
  }

  alias EnfermedadesApp.Domain.Users.Models.User

  @valid_hash "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890"

  setup do
    {:ok, user} =
      User.create(%{
        id: 10,
        name: "Ana Perez",
        email: "ana@example.com",
        password_hash: @valid_hash,
        role: :admin
      })

    {:ok, user: user}
  end

  describe "UserMapper" do
    test "maps input params -> DTO -> Domain -> Response DTO", %{user: user} do
      create_dto =
        UserMapper.to_create_dto(%{
          "name" => "Carlos",
          "email" => "CARLOS@example.com",
          "password" => "secret123",
          "role_id" => "3"
        })

      assert %CreateUserDTO{name: "Carlos", role_id: 3} = create_dto

      assert {:ok, %User{} = domain_user} = UserMapper.to_domain(create_dto, @valid_hash)
      assert domain_user.email == "carlos@example.com"
      assert domain_user.role == :estudiante

      update_dto = UserMapper.to_update_dto(%{"name" => "Ana Maria"})
      assert %UpdateUserDTO{name: "Ana Maria"} = update_dto
      assert {:ok, updated} = UserMapper.apply_update(user, update_dto)
      assert updated.name == "Ana Maria"

      query_dto = UserMapper.to_list_query_dto(%{"page" => "2", "per_page" => "5"})
      assert %ListUsersQueryDTO{page: 2, per_page: 5} = query_dto
      assert %{limit: 5, offset: 5} = UserMapper.to_list_filters(query_dto)

      response = UserMapper.to_response(user)
      assert %UserResponseDTO{id: 10, role_label: "Admin"} = response
      assert UserMapper.to_map(response)[:email] == "ana@example.com"

      list_response = UserMapper.to_list_response([user], page: 1, per_page: 10, total: 1)
      assert %UserListResponseDTO{total: 1} = list_response
      assert length(UserMapper.to_map(list_response).items) == 1
    end
  end

  describe "UserAuthMapper" do
    test "maps auth DTOs and AuthUserResponseDTO", %{user: user} do
      assert %LoginUserDTO{email: "a@b.com", password: "123"} =
               UserAuthMapper.to_login_dto(%{"email" => "a@b.com", "password" => "123"})

      assert %ChangePasswordDTO{current_password: "old", new_password: "new"} =
               UserAuthMapper.to_change_password_dto(%{
                 "current_password" => "old",
                 "new_password" => "new"
               })

      auth_dto = UserAuthMapper.to_auth_response(user, "jwt-token")
      assert %AuthUserResponseDTO{token: "jwt-token", token_type: "Bearer"} = auth_dto
      assert UserAuthMapper.to_map(auth_dto).token == "jwt-token"
    end
  end

  describe "UserEventMapper" do
    test "maps User entities to domain events and serialized envelopes", %{user: user} do
      created = UserEventMapper.to_created_event(user)
      assert %UserCreatedEvent{user_id: 10} = created

      {:ok, updated_user} = User.update(user, %{name: "Ana Maria"})
      updated = UserEventMapper.to_updated_event(updated_user, previous_user: user)
      assert %UserUpdatedEvent{changed_fields: [:name]} = updated

      assert %UserDeletedEvent{user_id: 10} = UserEventMapper.to_deleted_event(user)

      assert %UserPasswordChangedEvent{user_id: 10} =
               UserEventMapper.to_password_changed_event(user)

      assert %UserActivatedEvent{status: :active} = UserEventMapper.to_activated_event(user)
      assert %UserDeactivatedEvent{status: :inactive} = UserEventMapper.to_deactivated_event(user)

      envelope = UserEventMapper.to_map(created)
      assert envelope.event_type == "user.created"
      assert envelope.aggregate_id == 10
    end
  end
end
