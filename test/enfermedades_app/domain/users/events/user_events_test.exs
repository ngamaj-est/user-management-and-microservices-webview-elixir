defmodule EnfermedadesApp.Domain.Users.Events.UserEventsTest do
  use ExUnit.Case, async: true

  alias EnfermedadesApp.Domain.Users.Events.{
    UserActivatedEvent,
    UserCreatedEvent,
    UserDeactivatedEvent,
    UserDeletedEvent,
    UserEvent,
    UserPasswordChangedEvent,
    UserUpdatedEvent
  }

  alias EnfermedadesApp.Domain.Users.Models.User

  @valid_hash "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890"

  setup do
    {:ok, user} =
      User.create(%{
        id: 42,
        name: "Ana Perez",
        email: "ana@example.com",
        password_hash: @valid_hash,
        role: :admin
      })

    {:ok, user: user}
  end

  describe "UserCreatedEvent" do
    test "creates event from User without leaking password hash", %{user: user} do
      event = UserCreatedEvent.new(user)

      assert event.event_type == "user.created"
      assert is_binary(event.event_id)
      assert String.length(event.event_id) == 36
      assert %DateTime{} = event.occurred_at
      assert event.user_id == 42
      assert event.name == "Ana Perez"
      assert event.email == "ana@example.com"
      assert event.role == :admin
      assert event.status == :active
      refute Map.has_key?(Map.from_struct(event), :password_hash)
      assert UserEvent.domain_event?(event)
    end
  end

  describe "UserUpdatedEvent" do
    test "computes changed_fields automatically from previous_user", %{user: user} do
      {:ok, updated} = User.update(user, %{name: "Ana Maria", role: :estudiante})
      event = UserUpdatedEvent.new(updated, previous_user: user)

      assert event.event_type == "user.updated"
      assert event.user_id == 42
      assert event.name == "Ana Maria"
      assert event.role == :estudiante
      assert Enum.sort(event.changed_fields) == [:name, :role]
    end

    test "accepts explicit changed_fields, filters invalid fields, and diffs against maps", %{
      user: user
    } do
      occurred_at = ~U[2026-12-04 12:00:00Z]

      event =
        UserUpdatedEvent.new(user,
          changed_fields: [:email, :email, :password_hash, :unknown],
          event_id: "custom-event-id",
          occurred_at: occurred_at
        )

      assert event.event_id == "custom-event-id"
      assert event.occurred_at == occurred_at
      assert event.changed_fields == [:email]

      map_diff = UserUpdatedEvent.new(%{id: 42, name: "New Name"}, previous_user: user)
      assert map_diff.user_id == 42
      assert map_diff.changed_fields == [:name]
    end
  end

  describe "UserDeletedEvent" do
    test "creates event from user struct or user_id", %{user: user} do
      from_user = UserDeletedEvent.new(user)
      assert from_user.event_type == "user.deleted"
      assert from_user.user_id == 42
      assert from_user.email == "ana@example.com"

      from_id = UserDeletedEvent.new(99)
      assert from_id.event_type == "user.deleted"
      assert from_id.user_id == 99
      assert from_id.email == nil
    end
  end

  describe "UserPasswordChangedEvent" do
    test "creates event without sensitive password fields", %{user: user} do
      event = UserPasswordChangedEvent.new(user)

      assert event.event_type == "user.password_changed"
      assert event.user_id == 42
      assert event.email == "ana@example.com"
      refute Map.has_key?(Map.from_struct(event), :password)
      refute Map.has_key?(Map.from_struct(event), :password_hash)
    end
  end

  describe "UserActivatedEvent and UserDeactivatedEvent" do
    test "creates activation and deactivation events and enforces target status", %{user: user} do
      deactivated = User.deactivate(user)
      deactivated_event = UserDeactivatedEvent.new(deactivated)
      assert deactivated_event.event_type == "user.deactivated"
      assert deactivated_event.user_id == 42
      assert deactivated_event.status == :inactive

      assert UserDeactivatedEvent.new(user).status == :inactive
      assert UserDeactivatedEvent.new(%{id: 42, status: :active}).status == :inactive

      reactivated = User.activate(deactivated)
      activated_event = UserActivatedEvent.new(reactivated)
      assert activated_event.event_type == "user.activated"
      assert activated_event.user_id == 42
      assert activated_event.status == :active

      assert UserActivatedEvent.new(deactivated).status == :active
      assert UserActivatedEvent.new(%{id: 42, status: :inactive}).status == :active
    end
  end

  describe "UserEvent helpers" do
    test "normalizes id maps, supports keyword lists, and validates metadata", %{user: user} do
      occurred_at = ~U[2026-12-04 12:00:00Z]

      event =
        UserCreatedEvent.new(user,
          event_id: "evt-123",
          occurred_at: occurred_at
        )

      assert UserEvent.to_map(event) == %{
               event_id: "evt-123",
               event_type: "user.created",
               aggregate_type: "user",
               aggregate_id: 42,
               occurred_at: occurred_at,
               payload: %{
                 name: "Ana Perez",
                 email: "ana@example.com",
                 role: :admin,
                 status: :active
               }
             }

      from_map = UserDeletedEvent.new(%{id: 77, email: "x@y.com"})
      assert from_map.user_id == 77
      assert from_map.email == "x@y.com"

      from_kw = UserPasswordChangedEvent.new(id: 88, email: "kw@y.com")
      assert from_kw.user_id == 88
      assert from_kw.email == "kw@y.com"

      sanitized = UserCreatedEvent.new(user, event_id: "", occurred_at: "invalid")
      assert sanitized.event_id != ""
      assert %DateTime{} = sanitized.occurred_at
      assert UserEvent.domain_event?(sanitized)

      refute UserEvent.domain_event?(%{event_type: "user.created"})
      refute UserEvent.domain_event?(%{event | event_id: ""})
    end
  end
end
