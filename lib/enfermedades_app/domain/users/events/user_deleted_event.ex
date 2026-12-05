defmodule EnfermedadesApp.Domain.Users.Events.UserDeletedEvent do
  @moduledoc """
  Domain event emitted when a User is deleted.
  """

  alias EnfermedadesApp.Domain.Users.Events.UserEvent
  alias EnfermedadesApp.Domain.Users.Models.User

  @event_type "user.deleted"
  @fields [:user_id, :email]

  @type t :: %__MODULE__{
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: DateTime.t(),
          user_id: integer() | String.t() | nil,
          email: String.t() | nil
        }

  @enforce_keys [:event_id, :event_type, :occurred_at]
  defstruct [:event_id, :event_type, :occurred_at | @fields]

  @doc """
  Creates a `UserDeletedEvent` from a `%User{}` struct, attribute map, or user ID.
  """
  @spec new(User.t() | map() | keyword() | integer() | String.t(), keyword()) :: t()
  def new(user_or_id, opts \\ [])

  def new(user_id, opts) when is_integer(user_id) or is_binary(user_id) do
    UserEvent.build(__MODULE__, @event_type, %{user_id: user_id}, opts)
  end

  def new(user_or_attrs, opts) do
    attrs = UserEvent.extract_user_attrs(user_or_attrs, @fields)
    UserEvent.build(__MODULE__, @event_type, attrs, opts)
  end
end
