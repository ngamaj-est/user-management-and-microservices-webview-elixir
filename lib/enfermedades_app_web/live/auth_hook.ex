defmodule EnfermedadesAppWeb.Live.AuthHook do
  @moduledoc """
  LiveView `on_mount` hook for resolving `@current_scope` from the Phoenix
  session Guardian JWT and enforcing authentication / role boundaries.
  """

  use EnfermedadesAppWeb, :verified_routes

  import Phoenix.Component, only: [assign: 3]
  import Phoenix.LiveView, only: [put_flash: 3, redirect: 2]

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Domain.Users.Enums.UserRoleEnum
  alias EnfermedadesApp.Domain.Users.Models.User
  alias EnfermedadesApp.Infrastructure.Security.Guardian

  @empty_scope %{
    current_user: nil,
    auth_token: nil,
    admin?: false
  }

  @doc """
  LiveView lifecycle hook supporting:
  - `:mount_current_scope` — populates `@current_scope` without halting
  - `:require_authenticated_user` — redirects unauthenticated visitors to `/login`
  - `:redirect_if_authenticated` — redirects signed-in users to `/`
  - `:require_admin_user` — restricts access to `:admin` users
  """
  def on_mount(:mount_current_scope, _params, session, socket) do
    {:cont, assign_current_scope(socket, session)}
  end

  def on_mount(:require_authenticated_user, _params, session, socket) do
    socket = assign_current_scope(socket, session)

    if authenticated?(socket) do
      {:cont, socket}
    else
      {:halt,
       socket
       |> put_flash(:error, "Debes iniciar sesión para acceder al panel.")
       |> redirect(to: ~p"/login")}
    end
  end

  def on_mount(:redirect_if_authenticated, _params, session, socket) do
    socket = assign_current_scope(socket, session)

    if authenticated?(socket) do
      {:halt, redirect(socket, to: ~p"/")}
    else
      {:cont, socket}
    end
  end

  def on_mount(:require_admin_user, _params, session, socket) do
    socket = assign_current_scope(socket, session)

    cond do
      not authenticated?(socket) ->
        {:halt,
         socket
         |> put_flash(:error, "Debes iniciar sesión para acceder al panel.")
         |> redirect(to: ~p"/login")}

      socket.assigns.current_scope.admin? ->
        {:cont, socket}

      true ->
        {:halt,
         socket
         |> put_flash(:error, "Se requieren permisos de administrador para esta sección.")
         |> redirect(to: ~p"/")}
    end
  end

  @doc """
  Resolves the authenticated scope map from a Phoenix `session` map.
  """
  @spec resolve_scope(map()) :: %{
          current_user: UserResponseDTO.t() | nil,
          auth_token: String.t() | nil,
          admin?: boolean()
        }
  def resolve_scope(session) when is_map(session) do
    case Map.get(session, "auth_token") do
      token when is_binary(token) and token != "" ->
        verify_token_scope(token)

      _ ->
        @empty_scope
    end
  end

  def resolve_scope(_session), do: @empty_scope

  defp assign_current_scope(socket, session) do
    assign(socket, :current_scope, resolve_scope(session))
  end

  defp authenticated?(socket) do
    match?(%{current_user: %UserResponseDTO{}}, socket.assigns[:current_scope])
  end

  defp verify_token_scope(token) do
    with {:ok, %User{} = user, _claims} <- Guardian.resource_from_token(token),
         :ok <- User.ensure_active(user) do
      %{
        current_user: UserResponseDTO.from_domain(user),
        auth_token: token,
        admin?: user.role == UserRoleEnum.admin()
      }
    else
      _ -> @empty_scope
    end
  end
end
