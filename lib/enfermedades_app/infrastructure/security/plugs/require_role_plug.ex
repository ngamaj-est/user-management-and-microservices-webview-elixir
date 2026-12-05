defmodule EnfermedadesApp.Infrastructure.Security.Plugs.RequireRolePlug do
  @moduledoc """
  Plug that enforces role-based access control on the authenticated `User`.

  Usage:
      plug EnfermedadesApp.Infrastructure.Security.Plugs.RequireRolePlug, roles: [:admin]
  """

  @behaviour Plug

  alias EnfermedadesApp.Domain.Users.Enums.UserRoleEnum
  alias EnfermedadesApp.Domain.Users.Exceptions.UnauthorizedUserActionException
  alias EnfermedadesApp.Domain.Users.Models.User
  alias EnfermedadesApp.Infrastructure.Security.AuthErrorHandler

  @impl Plug
  def init(opts) when is_list(opts) do
    roles =
      opts
      |> Keyword.get(:roles, [UserRoleEnum.admin()])
      |> List.wrap()

    %{roles: roles, action: Keyword.get(opts, :action)}
  end

  def init(role) when is_atom(role), do: %{roles: [role], action: nil}

  @impl Plug
  def call(conn, %{roles: allowed_roles, action: action}) do
    case Guardian.Plug.current_resource(conn) do
      %User{} = user ->
        if user.role in allowed_roles do
          conn
        else
          exception =
            UnauthorizedUserActionException.exception(
              user_id: user.id,
              role: user.role,
              required_role: List.first(allowed_roles),
              action: action
            )

          AuthErrorHandler.send_domain_error(conn, exception)
        end

      _ ->
        AuthErrorHandler.auth_error(conn, {:unauthenticated, :missing_resource}, [])
    end
  end
end
