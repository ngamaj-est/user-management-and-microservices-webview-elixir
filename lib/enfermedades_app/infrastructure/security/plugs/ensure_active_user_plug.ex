defmodule EnfermedadesApp.Infrastructure.Security.Plugs.EnsureActiveUserPlug do
  @moduledoc """
  Plug that ensures the currently authenticated `User` resource is active.
  """

  @behaviour Plug

  alias EnfermedadesApp.Domain.Users.Models.User
  alias EnfermedadesApp.Infrastructure.Security.AuthErrorHandler

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, _opts) do
    case Guardian.Plug.current_resource(conn) do
      %User{} = user ->
        case User.ensure_active(user) do
          :ok -> conn
          {:error, exception} -> AuthErrorHandler.send_domain_error(conn, exception)
        end

      _ ->
        AuthErrorHandler.auth_error(conn, {:unauthenticated, :missing_resource}, [])
    end
  end
end
