defmodule EnfermedadesAppWeb.UsersLiveActions do
  @moduledoc """
  Command execution and RBAC mutation helpers for `UsersLive`.
  """

  use EnfermedadesAppWeb, :verified_routes

  import Phoenix.Component, only: [assign: 2, assign: 3, to_form: 2]
  import Phoenix.LiveView, only: [put_flash: 3, push_patch: 2, stream_insert: 3]

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Application.Users.Services.UserApplicationService
  alias EnfermedadesAppWeb.UsersLiveHelper

  def save_user(socket, :new, params) do
    with :ok <- ensure_admin(socket),
         {:ok, %UserResponseDTO{} = created} <- command_port().create_user(params) do
      socket
      |> UsersLiveHelper.load_users()
      |> put_flash(:info, "Usuario #{created.name} creado correctamente.")
      |> push_patch(to: ~p"/users")
    else
      {:error, err} -> user_form_error(socket, params, err)
    end
  end

  def save_user(socket, :edit, params) do
    with :ok <- ensure_admin(socket),
         {:ok, %UserResponseDTO{} = updated} <-
           command_port().update_user(socket.assigns.selected_user.id, params) do
      socket
      |> stream_insert(:users, updated)
      |> put_flash(:info, "Usuario #{updated.name} actualizado correctamente.")
      |> push_patch(to: ~p"/users")
    else
      {:error, err} -> user_form_error(socket, params, err)
    end
  end

  def save_password(socket, params) do
    with :ok <- ensure_admin(socket),
         {:ok, %UserResponseDTO{} = updated} <-
           command_port().change_password(socket.assigns.selected_user.id, params) do
      socket
      |> stream_insert(:users, updated)
      |> put_flash(:info, "Contraseña actualizada para #{updated.name}.")
      |> push_patch(to: ~p"/users")
    else
      {:error, err} ->
        assign(socket,
          password_form: to_form(params, as: :password),
          form_error: UsersLiveHelper.format_error(err)
        )
    end
  end

  def toggle_status(socket, id, fun, label) do
    with :ok <- ensure_admin(socket),
         {:ok, %UserResponseDTO{} = updated} <- apply(command_port(), fun, [id]) do
      socket
      |> maybe_refresh_selected(updated)
      |> stream_insert(:users, updated)
      |> put_flash(:info, "Usuario #{updated.name} #{label}.")
    else
      {:error, err} -> put_flash(socket, :error, UsersLiveHelper.format_error(err))
    end
  end

  def delete_user(socket, id) do
    with :ok <- ensure_admin(socket),
         :ok <- command_port().delete_user(id) do
      updated_socket =
        socket
        |> UsersLiveHelper.load_users()
        |> put_flash(:info, "Usuario eliminado correctamente.")

      if selected_deleted?(updated_socket.assigns.selected_user, id) do
        push_patch(updated_socket, to: ~p"/users")
      else
        updated_socket
      end
    else
      {:error, err} -> put_flash(socket, :error, UsersLiveHelper.format_error(err))
    end
  end

  defp user_form_error(socket, params, err) do
    assign(socket,
      user_form: to_form(params, as: :user),
      form_error: UsersLiveHelper.format_error(err)
    )
  end

  defp maybe_refresh_selected(socket, %UserResponseDTO{id: id} = updated) do
    if match?(%UserResponseDTO{id: ^id}, socket.assigns.selected_user) do
      assign(socket, :selected_user, updated)
    else
      socket
    end
  end

  defp selected_deleted?(%UserResponseDTO{id: sel_id}, id), do: to_string(sel_id) == to_string(id)
  defp selected_deleted?(_, _id), do: false

  defp ensure_admin(%{assigns: %{current_scope: %{admin?: true}}}), do: :ok
  defp ensure_admin(_socket), do: {:error, "Solo un administrador puede realizar esta acción."}

  defp command_port do
    Application.get_env(:enfermedades_app, :user_command_port, UserApplicationService)
  end
end
