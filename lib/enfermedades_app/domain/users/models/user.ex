defmodule EnfermedadesApp.Domain.Users.Models.User do
  alias EnfermedadesApp.Domain.Users.Enums.{UserRoleEnum, UserStatusEnum}
  alias EnfermedadesApp.Domain.Users.ValueObjects.Email

  @enforce_keys [:name, :email, :password_hash, :role, :status]
  defstruct [:id, :name, :email, :password_hash, :role, :status, :created_at, :updated_at]

  def create(%{name: name, email: raw_email, password_hash: hash} = attrs) do
    raw_role = Map.get(attrs, :role) || Map.get(attrs, :role_id) || UserRoleEnum.user()

    with :ok <- validate_name(name),
         {:ok, email} <- Email.new(raw_email),
         :ok <- validate_hash(hash),
         {:ok, role} <- UserRoleEnum.parse(raw_role) do
      {:ok,
       %__MODULE__{
         id: Map.get(attrs, :id),
         name: String.trim(name),
         email: email.value,
         password_hash: hash,
         role: role,
         status: UserStatusEnum.active()
       }}
    end
  end

  def update(%__MODULE__{} = user, attrs) do
    raw_name = Map.get(attrs, :name) || user.name
    raw_email = Map.get(attrs, :email) || user.email
    raw_role = Map.get(attrs, :role) || Map.get(attrs, :role_id) || user.role
    raw_status = Map.get(attrs, :status) || user.status

    with :ok <- validate_name(raw_name),
         {:ok, email} <- Email.new(raw_email),
         {:ok, role} <- UserRoleEnum.parse(raw_role),
         {:ok, status} <- UserStatusEnum.parse(raw_status) do
      {:ok,
       %{
         user
         | name: String.trim(raw_name),
           email: email.value,
           role: role,
           status: status
       }}
    end
  end

  def active?(%__MODULE__{status: status}), do: status == UserStatusEnum.active()
  def admin?(%__MODULE__{role: role}), do: role == UserRoleEnum.admin()

  defp validate_name(name) when is_binary(name) do
    if String.length(String.trim(name)) >= 3, do: :ok, else: {:error, :invalid_user_name}
  end

  defp validate_name(_), do: {:error, :invalid_user_name}

  defp validate_hash(hash) when is_binary(hash) and byte_size(hash) > 10, do: :ok
  defp validate_hash(_), do: {:error, :invalid_password_hash}
end
