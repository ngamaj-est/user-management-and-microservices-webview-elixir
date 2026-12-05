defmodule EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Mappers.UserPersistenceMapper do
  @moduledoc """
  Maps between `UserSchema` Ecto persistence records/changesets and `User`
  domain entities/exceptions.
  """

  alias EnfermedadesApp.Domain.Users.Enums.{UserRoleEnum, UserStatusEnum}

  alias EnfermedadesApp.Domain.Users.Exceptions.{
    InvalidUserDataException,
    UserAlreadyExistsException
  }

  alias EnfermedadesApp.Domain.Users.Models.User

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.{
    RoleSchema,
    UserSchema
  }

  @field_to_reason %{
    name: :invalid_user_name,
    email: :invalid_user_email,
    password: :invalid_password_hash,
    role_id: :invalid_user_role,
    status: :invalid_user_status
  }

  @doc """
  Converts a `UserSchema` record into a `User` domain entity.
  """
  @spec to_domain(UserSchema.t()) :: User.t()
  def to_domain(%UserSchema{} = schema) do
    %User{
      id: schema.id,
      name: schema.name,
      email: schema.email,
      password_hash: schema.password,
      role: resolve_role(schema),
      status: resolve_status(schema.status),
      created_at: schema.created_at,
      updated_at: schema.updated_at
    }
  end

  @doc """
  Converts a `User` domain entity into persistence attributes for `UserSchema.changeset/2`.
  """
  @spec to_schema_attrs(User.t()) :: map()
  def to_schema_attrs(%User{} = user) do
    %{
      name: user.name,
      email: user.email,
      password: user.password_hash,
      status: Atom.to_string(user.status),
      role_id: UserRoleEnum.to_id(user.role)
    }
  end

  @doc """
  Translates an invalid `Ecto.Changeset` into a User domain exception.
  """
  @spec changeset_error_to_domain(Ecto.Changeset.t()) ::
          %UserAlreadyExistsException{} | %InvalidUserDataException{}
  def changeset_error_to_domain(%Ecto.Changeset{errors: errors} = changeset) do
    if unique_email_error?(errors) do
      email = Ecto.Changeset.get_field(changeset, :email)
      UserAlreadyExistsException.exception(email: email)
    else
      case errors do
        [{field, _} | _] ->
          reason = Map.get(@field_to_reason, field, :invalid_user_data)
          InvalidUserDataException.from_reason(reason, field: field)

        _ ->
          InvalidUserDataException.exception([])
      end
    end
  end

  defp resolve_role(%UserSchema{role: %RoleSchema{name: role_name}}) when is_binary(role_name) do
    case UserRoleEnum.parse(role_name) do
      {:ok, role} -> role
      {:error, _} -> UserRoleEnum.user()
    end
  end

  defp resolve_role(%UserSchema{role_id: role_id}) do
    case UserRoleEnum.from_id(role_id) do
      {:ok, role} -> role
      {:error, _} -> UserRoleEnum.user()
    end
  end

  defp resolve_status(raw_status) do
    case UserStatusEnum.parse(raw_status) do
      {:ok, status} -> status
      {:error, _} -> UserStatusEnum.active()
    end
  end

  defp unique_email_error?(errors) do
    Enum.any?(errors, fn
      {:email, {_msg, opts}} -> Keyword.get(opts, :constraint) == :unique
      _ -> false
    end)
  end
end
