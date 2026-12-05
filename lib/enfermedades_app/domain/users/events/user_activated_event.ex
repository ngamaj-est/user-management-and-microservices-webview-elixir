defmodule EnfermedadesApp.Domain.Users.Events.UserActivatedEvent do
  @moduledoc """
  Domain event emitted when a User account is activated.
  """

  alias EnfermedadesApp.Domain.Users.Enums.UserStatusEnum
  alias EnfermedadesApp.Domain.Users.Events.UserEvent
  alias EnfermedadesApp.Domain.Users.Models.User

  @event_type "user.activated"
  @fields [:user_id, :email, :status]

  @type t :: %__MODULE__{
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: DateTime.t(),
          user_id: integer() | String.t() | nil,
          email: String.t() | nil,
          status: UserStatusEnum.t()
        }

  @enforce_keys [:event_id, :event_type, :occurred_at]
  defstruct [
    :event_id,
    :event_type,
    :occurred_at,
    :user_id,
    :email,
    status: UserStatusEnum.active()
  ]

  @doc """
  Creates a `UserActivatedEvent` from a `%User{}` struct or attribute map.
  """
  @spec new(User.t() | map() | keyword(), keyword()) :: t()
  def new(user_or_attrs, opts \\ []) do
    attrs = UserEvent.extract_user_attrs(user_or_attrs, @fields)
    UserEvent.build(__MODULE__, @event_type, attrs, opts)
  end
end
