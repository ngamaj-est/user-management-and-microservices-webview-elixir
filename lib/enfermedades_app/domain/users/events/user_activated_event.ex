defmodule EnfermedadesApp.Domain.Users.Events.UserActivatedEvent do
  @moduledoc """
  Domain event emitted when a User account is activated.
  """

  alias EnfermedadesApp.Domain.Users.Enums.UserStatusEnum
  alias EnfermedadesApp.Domain.Users.Events.UserEvent
  alias EnfermedadesApp.Domain.Users.Models.User

  @event_type "user.activated"
  @fields [:user_id, :email]

  @type t :: %__MODULE__{
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: DateTime.t(),
          user_id: integer() | String.t() | nil,
          email: String.t() | nil,
          status: UserStatusEnum.t()
        }

  @enforce_keys [:event_id, :event_type, :occurred_at]
  defstruct [:event_id, :event_type, :occurred_at, :user_id, :email, status: :active]

  @spec new(keyword() | map()) :: %{
          __struct__: atom(),
          event_id: binary(),
          event_type: binary(),
          occurred_at: DateTime.t(),
          user_id: nil | binary() | integer()
        }
  @doc """
  Creates a `UserActivatedEvent` from a `%User{}` struct or attribute collection.

  Always records `status: :active` regardless of the input's previous status.
  """
  @spec new(User.t() | map() | keyword(), keyword()) :: t()
  def new(user_or_attrs, opts \\ []) do
    UserEvent.from_user(__MODULE__, @event_type, user_or_attrs, @fields, opts, %{status: :active})
  end
end
