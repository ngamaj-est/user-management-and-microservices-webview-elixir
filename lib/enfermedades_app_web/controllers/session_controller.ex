defmodule EnfermedadesAppWeb.SessionController do
  @moduledoc """
  Browser session controller for signing in and out with Guardian JWT stored in
  the encrypted Phoenix cookie session for LiveView consumption.
  """

  use EnfermedadesAppWeb, :controller

  alias EnfermedadesApp.Application.Users.DTOs.AuthUserResponseDTO
  alias EnfermedadesApp.Application.Users.Services.UserApplicationService

  @doc """
  Authenticates user credentials via `UserAuthPort` and stores the JWT token
  in the Phoenix session.
  """
  def create(conn, params) do
    credentials = extract_credentials(params)

    case auth_port(conn).login(credentials, deps(conn)) do
      {:ok, %AuthUserResponseDTO{token: token, user: user}} ->
        conn
        |> configure_session(renew: true)
        |> put_session(:auth_token, token)
        |> put_flash(:info, "Sesión iniciada como #{user.name}.")
        |> redirect(to: ~p"/")

      {:error, error} ->
        conn
        |> put_flash(:error, format_error(error))
        |> redirect(to: ~p"/login")
    end
  end

  @doc """
  Clears the active browser session and redirects to the login page.
  """
  def delete(conn, _params) do
    conn
    |> configure_session(drop: true)
    |> put_flash(:info, "Sesión cerrada correctamente.")
    |> redirect(to: ~p"/login")
  end

  defp extract_credentials(%{"login" => creds}) when is_map(creds), do: creds
  defp extract_credentials(%{"user" => creds}) when is_map(creds), do: creds
  defp extract_credentials(params) when is_map(params), do: params
  defp extract_credentials(_), do: %{}

  defp deps(conn), do: Map.get(conn.assigns, :user_deps, [])

  defp auth_port(conn) do
    Map.get(conn.assigns, :user_auth_port) ||
      Application.get_env(:enfermedades_app, :user_auth_port, UserApplicationService)
  end

  defp format_error(error) when is_exception(error), do: Exception.message(error)
  defp format_error(_), do: "Correo electrónico o contraseña inválidos."
end
