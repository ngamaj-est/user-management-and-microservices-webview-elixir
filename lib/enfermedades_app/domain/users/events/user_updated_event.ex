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
  Creates a `UserUpdatedEvent` from a `%User{}` struct or attribute collection.

  Accepts `:changed_fields` or `:previous_user` in `opts` to record which
  non-sensitive fields changed.
  """
  def new(user_or_attrs, opts \\ []) do
    changed_fields = resolve_changed_fields(user_or_attrs, opts)

    UserEvent.from_user(__MODULE__, @event_type, user_or_attrs, @fields, opts, %{
      changed_fields: changed_fields
    })
  end

  defp resolve_changed_fields(user_or_attrs, opts) do
    case Keyword.fetch(opts, :changed_fields) do
      {:ok, fields} when is_list(fields) ->
        fields
        |> Enum.filter(&(&1 in @tracked_fields))
        |> Enum.uniq()

      _ ->
        case Keyword.get(opts, :previous_user) do
          %User{} = previous when is_map(user_or_attrs) ->
            diff_user_fields(previous, user_or_attrs)

          _ ->
            []
        end
    end
  end

  defp diff_user_fields(%User{} = previous, %User{} = current) do
    Enum.filter(@tracked_fields, fn field ->
      Map.get(previous, field) != Map.get(current, field)
    end)
  end

  defp diff_user_fields(%User{} = previous, attrs) when is_map(attrs) do
    Enum.filter(@tracked_fields, fn field ->
      case Map.fetch(attrs, field) do
        {:ok, new_value} -> Map.get(previous, field) != new_value
        :error -> false
      end
    end)
  end
end
