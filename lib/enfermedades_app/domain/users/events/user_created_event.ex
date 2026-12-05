defmodule EnfermedadesApp.Domain.Users.Events.UserCreatedEvent do
  @moduledoc """
  Domain event emitted when a new User is created.
  """

  alias EnfermedadesApp.Domain.Users.Enums.{UserRoleEnum, UserStatusEnum}
  alias EnfermedadesApp.Domain.Users.Events.UserEvent
  alias EnfermedadesApp.Domain.Users.Models.User

  @event_type "user.created"
  @fields [:user_id, :name, :email, :role, :status]

  @type t :: %__MODULE__{
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: DateTime.t(),
          user_id: integer() | String.t() | nil,
          name: String.t() | nil,
          email: String.t() | nil,
          role: UserRoleEnum.t() | nil,
          status: UserStatusEnum.t() | nil
        }

  @enforce_keys [:event_id, :event_type, :occurred_at]
  defstruct [:event_id, :event_type, :occurred_at | @fields]

  @doc """
  Creates a `UserCreatedEvent` from a `%User{}` struct or attribute map.
  """
  @spec new(User.t() | map() | keyword(), keyword()) :: t()
  def new(user_or_attrs, opts \\ []) do
    attrs = UserEvent.extract_user_attrs(user_or_attrs, @fields)
    UserEvent.build(__MODULE__, @event_type, attrs, opts)
  end
end
