defmodule EnfermedadesApp.Domain.Users.Events.UserUpdatedEvent do
  @moduledoc """
  Domain event emitted when a User's attributes are updated.
  """

  alias EnfermedadesApp.Domain.Users.Enums.{UserRoleEnum, UserStatusEnum}
  alias EnfermedadesApp.Domain.Users.Events.UserEvent
  alias EnfermedadesApp.Domain.Users.Models.User

  @event_type "user.updated"
  @tracked_fields [:name, :email, :role, :status]
  @fields [:user_id | @tracked_fields]

  @type t :: %__MODULE__{
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: DateTime.t(),
          user_id: integer() | String.t() | nil,
          name: String.t() | nil,
          email: String.t() | nil,
          role: UserRoleEnum.t() | nil,
          status: UserStatusEnum.t() | nil,
          changed_fields: [atom()]
        }

  @enforce_keys [:event_id, :event_type, :occurred_at]
  defstruct [:event_id, :event_type, :occurred_at, changed_fields: []] ++ @fields

  @doc """
  Creates a `UserUpdatedEvent` from a `%User{}` struct or attribute map.

  Accepts `:changed_fields` or `:previous_user` in `opts` to record which
  non-sensitive fields changed.
  """
  @spec new(User.t() | map() | keyword(), keyword()) :: t()
  def new(user_or_attrs, opts \\ []) do
    attrs =
      user_or_attrs
      |> UserEvent.extract_user_attrs(@fields)
      |> Map.put(:changed_fields, resolve_changed_fields(user_or_attrs, opts))

    UserEvent.build(__MODULE__, @event_type, attrs, opts)
  end

  defp resolve_changed_fields(user_or_attrs, opts) do
    cond do
      is_list(Keyword.get(opts, :changed_fields)) ->
        Keyword.fetch!(opts, :changed_fields)

      match?(%User{}, user_or_attrs) and match?(%User{}, Keyword.get(opts, :previous_user)) ->
        diff_user_fields(Keyword.fetch!(opts, :previous_user), user_or_attrs)

      true ->
        []
    end
  end

  defp diff_user_fields(%User{} = previous, %User{} = current) do
    Enum.filter(@tracked_fields, fn field ->
      Map.get(previous, field) != Map.get(current, field)
    end)
  end
end
