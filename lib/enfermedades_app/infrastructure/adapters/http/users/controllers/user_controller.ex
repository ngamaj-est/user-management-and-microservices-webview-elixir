defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Users.Controllers.UserController do
  @moduledoc """
  HTTP REST controller adapter for User CRUDL, lifecycle, and authentication endpoints.

  Translates HTTP requests into Application commands/queries via `UserHttpMapper`
  and renders OpenAPI-documented JSON responses.
  """

  use EnfermedadesAppWeb, :controller
  use OpenApiSpex.ControllerSpecs

  alias EnfermedadesApp.Application.Users.Commands.{
    ActivateUserCommand,
    ChangeUserPasswordCommand,
    CreateUserCommand,
    DeactivateUserCommand,
    DeleteUserCommand,
    LoginUserCommand,
    UpdateUserCommand
  }

  alias EnfermedadesApp.Application.Users.DTOs.{
    AuthUserResponseDTO,
    UserListResponseDTO,
    UserResponseDTO
  }

  alias EnfermedadesApp.Application.Users.Queries.{
    GetUserByIdQuery,
    ListUsersQuery
  }

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.{
    AuthHttpResponseDTO,
    ChangePasswordRequestDTO,
    CreateUserRequestDTO,
    LoginUserRequestDTO,
    UpdateUserRequestDTO,
    UserErrorHttpResponseDTO,
    UserHttpResponseDTO,
    UserListHttpResponseDTO
  }

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.Mappers.UserHttpMapper

  tags(["Users"])

  operation(:index,
    summary: "List users",
    description: "Returns a filtered and paginated list of users.",
    parameters: [
      status: [in: :query, type: :string, description: "Filter by status (active/inactive)"],
      role: [in: :query, type: :string, description: "Filter by role (admin/user/estudiante)"],
      role_id: [in: :query, type: :integer, description: "Filter by role ID"],
      search: [in: :query, type: :string, description: "Search by name or email"],
      page: [in: :query, type: :integer, description: "Page number (default 1)"],
      per_page: [in: :query, type: :integer, description: "Page size (default 20, max 100)"]
    ],
    responses: [
      ok: {"Paginated users list", "application/json", UserListHttpResponseDTO}
    ]
  )

  def index(conn, params) do
    result =
      params
      |> UserHttpMapper.to_list_query_dto()
      |> ListUsersQuery.execute(deps(conn))

    respond(conn, result, :ok)
  end

  operation(:show,
    summary: "Get user by ID",
    parameters: [
      id: [in: :path, type: :integer, required: true, description: "User ID"]
    ],
    responses: [
      ok: {"User details", "application/json", UserHttpResponseDTO},
      not_found: {"User not found", "application/json", UserErrorHttpResponseDTO}
    ]
  )

  def show(conn, %{"id" => id}) do
    result = GetUserByIdQuery.execute(id, deps(conn))
    respond(conn, result, :ok)
  end

  operation(:create,
    summary: "Create user",
    request_body: {"User creation payload", "application/json", CreateUserRequestDTO},
    responses: [
      created: {"Created user", "application/json", UserHttpResponseDTO},
      conflict: {"User already exists", "application/json", UserErrorHttpResponseDTO},
      unprocessable_entity: {"Validation error", "application/json", UserErrorHttpResponseDTO}
    ]
  )

  def create(conn, params) do
    result =
      params
      |> UserHttpMapper.to_create_dto()
      |> CreateUserCommand.execute(deps(conn))

    respond(conn, result, :created)
  end

  operation(:update,
    summary: "Update user",
    parameters: [
      id: [in: :path, type: :integer, required: true, description: "User ID"]
    ],
    request_body: {"User update payload", "application/json", UpdateUserRequestDTO},
    responses: [
      ok: {"Updated user", "application/json", UserHttpResponseDTO},
      not_found: {"User not found", "application/json", UserErrorHttpResponseDTO},
      conflict: {"Email already exists", "application/json", UserErrorHttpResponseDTO},
      unprocessable_entity: {"Validation error", "application/json", UserErrorHttpResponseDTO}
    ]
  )

  def update(conn, %{"id" => id} = params) do
    dto = UserHttpMapper.to_update_dto(params)
    result = UpdateUserCommand.execute(id, dto, deps(conn))
    respond(conn, result, :ok)
  end

  operation(:delete,
    summary: "Delete user",
    parameters: [
      id: [in: :path, type: :integer, required: true, description: "User ID"]
    ],
    responses: [
      no_content: "User deleted",
      not_found: {"User not found", "application/json", UserErrorHttpResponseDTO}
    ]
  )

  def delete(conn, %{"id" => id}) do
    result = DeleteUserCommand.execute(id, deps(conn))
    respond(conn, result, :no_content)
  end

  operation(:activate,
    summary: "Activate user account",
    parameters: [
      id: [in: :path, type: :integer, required: true, description: "User ID"]
    ],
    responses: [
      ok: {"Activated user", "application/json", UserHttpResponseDTO},
      not_found: {"User not found", "application/json", UserErrorHttpResponseDTO}
    ]
  )

  def activate(conn, %{"id" => id}) do
    result = ActivateUserCommand.execute(id, deps(conn))
    respond(conn, result, :ok)
  end

  operation(:deactivate,
    summary: "Deactivate user account",
    parameters: [
      id: [in: :path, type: :integer, required: true, description: "User ID"]
    ],
    responses: [
      ok: {"Deactivated user", "application/json", UserHttpResponseDTO},
      not_found: {"User not found", "application/json", UserErrorHttpResponseDTO}
    ]
  )

  def deactivate(conn, %{"id" => id}) do
    result = DeactivateUserCommand.execute(id, deps(conn))
    respond(conn, result, :ok)
  end

  operation(:change_password,
    summary: "Change user password",
    parameters: [
      id: [in: :path, type: :integer, required: true, description: "User ID"]
    ],
    request_body: {"Password change payload", "application/json", ChangePasswordRequestDTO},
    responses: [
      ok: {"Updated user", "application/json", UserHttpResponseDTO},
      unauthorized: {"Invalid current password", "application/json", UserErrorHttpResponseDTO},
      forbidden: {"Inactive user", "application/json", UserErrorHttpResponseDTO},
      not_found: {"User not found", "application/json", UserErrorHttpResponseDTO},
      unprocessable_entity: {"Validation error", "application/json", UserErrorHttpResponseDTO}
    ]
  )

  def change_password(conn, %{"id" => id} = params) do
    dto = UserHttpMapper.to_change_password_dto(params)
    result = ChangeUserPasswordCommand.execute(id, dto, deps(conn))
    respond(conn, result, :ok)
  end

  operation(:login,
    summary: "Authenticate user",
    request_body: {"User login credentials", "application/json", LoginUserRequestDTO},
    responses: [
      ok: {"Authentication token and user", "application/json", AuthHttpResponseDTO},
      unauthorized: {"Invalid credentials", "application/json", UserErrorHttpResponseDTO},
      forbidden: {"Inactive user", "application/json", UserErrorHttpResponseDTO}
    ]
  )

  def login(conn, params) do
    result =
      params
      |> UserHttpMapper.to_login_dto()
      |> LoginUserCommand.execute(deps(conn))

    respond(conn, result, :ok)
  end

  defp deps(conn), do: Map.get(conn.assigns, :user_deps, [])

  defp respond(conn, {:ok, %UserResponseDTO{} = dto}, status) do
    conn
    |> put_status(status)
    |> json(UserHttpMapper.to_http_response(dto))
  end

  defp respond(conn, {:ok, %UserListResponseDTO{} = dto}, status) do
    conn
    |> put_status(status)
    |> json(UserHttpMapper.to_http_list_response(dto))
  end

  defp respond(conn, {:ok, %AuthUserResponseDTO{} = dto}, status) do
    conn
    |> put_status(status)
    |> json(UserHttpMapper.to_auth_http_response(dto))
  end

  defp respond(conn, :ok, :no_content) do
    send_resp(conn, :no_content, "")
  end

  defp respond(conn, {:error, error}, _status) do
    {http_status, error_dto} = UserHttpMapper.to_error_response(error)

    conn
    |> put_status(http_status)
    |> json(error_dto)
  end
end
