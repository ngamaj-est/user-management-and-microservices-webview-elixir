defmodule EnfermedadesApp.Domain.Users.Models.User do
  @moduledoc """
  Domain entity representing a User aggregate in the system.

  Enforces business invariants for user creation, updates, password changes,
  account status transitions, and role-based domain checks.
  """

  alias EnfermedadesApp.Domain.Users.Enums.{UserRoleEnum, UserStatusEnum}

  alias EnfermedadesApp.Domain.Users.Exceptions.{
    InvalidUserDataException,
    UnauthorizedUserActionException,
    UserInactiveException
  }

  alias EnfermedadesApp.Domain.Users.ValueObjects.Email

  @min_name_length 3
  @max_name_length 100
  @max_email_length 150
  @max_raw_email_bytes 512
  @min_hash_bytes 11
  @max_hash_bytes 255

  @type t :: %__MODULE__{
          id: integer() | String.t() | nil,
          name: String.t(),
          email: String.t(),
          password_hash: String.t(),
          role: UserRoleEnum.t(),
          status: UserStatusEnum.t(),
          created_at: DateTime.t() | NaiveDateTime.t() | nil,
          updated_at: DateTime.t() | NaiveDateTime.t() | nil
        }

  @enforce_keys [:name, :email, :password_hash, :role, :status]
  defstruct [:id, :name, :email, :password_hash, :role, :status, :created_at, :updated_at]

  @doc """
  Creates a new validated `User` entity from raw attributes.

  Defaults `:role` to `:user` and `:status` to `:active` when omitted or `nil`.
  Returns `{:error, %InvalidUserDataException{}}` if any invariant is violated.
  """
  @spec create(map()) :: {:ok, t()} | {:error, %InvalidUserDataException{}}
  def create(attrs) when is_map(attrs) do
    with {:ok, name} <- normalize_name(Map.get(attrs, :name)),
         {:ok, email} <- validate_email(Map.get(attrs, :email)),
         {:ok, hash} <- validate_hash(Map.get(attrs, :password_hash)),
         {:ok, role} <- parse_create_role(attrs),
         {:ok, status} <- parse_create_status(attrs) do
      {:ok,
       %__MODULE__{
         id: Map.get(attrs, :id),
         name: name,
         email: email,
         password_hash: hash,
         role: role,
         status: status,
         created_at: Map.get(attrs, :created_at),
         updated_at: Map.get(attrs, :updated_at)
       }}
    else
      {:error, reason} -> {:error, InvalidUserDataException.from_reason(reason)}
    end
  end

  def create(_attrs) do
    {:error, InvalidUserDataException.exception(message: "User attributes must be a map")}
  end

  @doc """
  Updates an existing `User` entity with the supplied partial attributes.

  Only fields present in `attrs` are validated and updated; omitted fields
  preserve their existing values without re-running validation.
  """
  @spec update(t(), map()) :: {:ok, t()} | {:error, %InvalidUserDataException{}}
  def update(%__MODULE__{} = user, attrs) when is_map(attrs) do
    with {:ok, name} <- maybe_update(attrs, :name, user.name, &normalize_name/1),
         {:ok, email} <- maybe_update(attrs, :email, user.email, &validate_email/1),
         {:ok, hash} <- maybe_update(attrs, :password_hash, user.password_hash, &validate_hash/1),
         {:ok, role} <- maybe_update_role(attrs, user.role),
         {:ok, status} <- maybe_update(attrs, :status, user.status, &UserStatusEnum.parse/1) do
      {:ok,
       %{
         user
         | name: name,
           email: email,
           password_hash: hash,
           role: role,
           status: status,
           updated_at: Map.get(attrs, :updated_at, user.updated_at)
       }}
    else
      {:error, reason} -> {:error, InvalidUserDataException.from_reason(reason)}
    end
  end

  def update(%__MODULE__{}, _attrs) do
    {:error, InvalidUserDataException.exception(message: "Update attributes must be a map")}
  end

  @doc """
  Updates the user's password hash after validating hash invariants.
  """
  @spec change_password(t(), String.t()) :: {:ok, t()} | {:error, %InvalidUserDataException{}}
  def change_password(%__MODULE__{} = user, new_hash) do
    case validate_hash(new_hash) do
      {:ok, hash} -> {:ok, %{user | password_hash: hash}}
      {:error, reason} -> {:error, InvalidUserDataException.from_reason(reason)}
    end
  end

  @doc """
  Marks the user as active.
  """
  @spec activate(t()) :: t()
  def activate(%__MODULE__{} = user) do
    active = UserStatusEnum.active()
    if user.status == active, do: user, else: %{user | status: active}
  end

  @doc """
  Marks the user as inactive.
  """
  @spec deactivate(t()) :: t()
  def deactivate(%__MODULE__{} = user) do
    inactive = UserStatusEnum.inactive()
    if user.status == inactive, do: user, else: %{user | status: inactive}
  end

  @doc """
  Returns `true` when the user's status is `:active`.
  """
  @spec active?(t()) :: boolean()
  def active?(%__MODULE__{status: status}), do: status == UserStatusEnum.active()

  @doc """
  Returns `true` when the user has the `:admin` role.
  """
  @spec admin?(t()) :: boolean()
  def admin?(%__MODULE__{role: role}), do: role == UserRoleEnum.admin()

  @doc """
  Ensures the user is active, returning `{:error, %UserInactiveException{}}` otherwise.
  """
  @spec ensure_active(t()) :: :ok | {:error, %UserInactiveException{}}
  def ensure_active(%__MODULE__{} = user) do
    if active?(user) do
      :ok
    else
      {:error, UserInactiveException.exception(user_id: user.id, email: user.email)}
    end
  end

  @doc """
  Ensures the user has the `:admin` role, returning `{:error, %UnauthorizedUserActionException{}}` otherwise.
  """
  @spec ensure_admin(t(), keyword()) :: :ok | {:error, %UnauthorizedUserActionException{}}
  def ensure_admin(%__MODULE__{} = user, opts \\ []) when is_list(opts) do
    if admin?(user) do
      :ok
    else
      {:error,
       UnauthorizedUserActionException.exception(
         user_id: user.id,
         role: user.role,
         required_role: UserRoleEnum.admin(),
         action: Keyword.get(opts, :action)
       )}
    end
  end

  defp maybe_update(attrs, key, current, validator) do
    case Map.fetch(attrs, key) do
      {:ok, value} -> validator.(value)
      :error -> {:ok, current}
    end
  end

  defp parse_create_role(attrs) do
    case resolve_role_value(attrs) do
      {:ok, nil} -> {:ok, UserRoleEnum.user()}
      {:ok, raw_role} -> UserRoleEnum.parse(raw_role)
      :error -> {:ok, UserRoleEnum.user()}
    end
  end

  defp maybe_update_role(attrs, current_role) do
    case resolve_role_value(attrs) do
      {:ok, raw_role} -> UserRoleEnum.parse(raw_role)
      :error -> {:ok, current_role}
    end
  end

  defp resolve_role_value(attrs) do
    cond do
      Map.has_key?(attrs, :role) and not is_nil(attrs.role) -> {:ok, attrs.role}
      Map.has_key?(attrs, :role_id) and not is_nil(attrs.role_id) -> {:ok, attrs.role_id}
      Map.has_key?(attrs, :role) -> {:ok, nil}
      Map.has_key?(attrs, :role_id) -> {:ok, nil}
      true -> :error
    end
  end

  defp parse_create_status(attrs) do
    case Map.fetch(attrs, :status) do
      {:ok, nil} -> {:ok, UserStatusEnum.active()}
      {:ok, raw_status} -> UserStatusEnum.parse(raw_status)
      :error -> {:ok, UserStatusEnum.active()}
    end
  end

  defp normalize_name(name) when is_binary(name) do
    trimmed = String.trim(name)
    length = String.length(trimmed)

    if length >= @min_name_length and length <= @max_name_length do
      {:ok, trimmed}
    else
      {:error, :invalid_user_name}
    end
  end

  defp normalize_name(_), do: {:error, :invalid_user_name}

  defp validate_email(raw_email)
       when is_binary(raw_email) and byte_size(raw_email) <= @max_raw_email_bytes do
    with {:ok, %Email{value: value}} <- Email.new(raw_email) do
      if String.length(value) <= @max_email_length do
        {:ok, value}
      else
        {:error, :invalid_user_email}
      end
    end
  end

  defp validate_email(_), do: {:error, :invalid_user_email}

  defp validate_hash(hash)
       when is_binary(hash) and byte_size(hash) >= @min_hash_bytes and
              byte_size(hash) <= @max_hash_bytes do
    if blank?(hash), do: {:error, :invalid_password_hash}, else: {:ok, hash}
  end

  defp validate_hash(_), do: {:error, :invalid_password_hash}

  # Avoids allocating a trimmed copy of the hash just to reject whitespace-only strings.
  defp blank?(<<byte, rest::binary>>) when byte in [?\s, ?\t, ?\n, ?\r], do: blank?(rest)
  defp blank?(<<>>), do: true
  defp blank?(_), do: false
end
