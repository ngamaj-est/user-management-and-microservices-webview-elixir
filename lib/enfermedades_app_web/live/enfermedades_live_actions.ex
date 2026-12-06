defmodule EnfermedadesAppWeb.EnfermedadesLiveActions do
  @moduledoc """
  Command execution and RBAC mutation helpers for `EnfermedadesLive`.
  """

  use EnfermedadesAppWeb, :verified_routes

  import Phoenix.Component, only: [assign: 2, to_form: 2]
  import Phoenix.LiveView, only: [put_flash: 3, push_patch: 2, stream_insert: 3]

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadResponseDTO
  alias EnfermedadesApp.Application.Enfermedades.Services.EnfermedadApplicationService
  alias EnfermedadesAppWeb.EnfermedadesLiveHelper

  @boolean_keys ~w(es_contagiosa es_cubierta_por_pos requiere_incapacidad)

  def ensure_admin(%{assigns: %{current_scope: %{admin?: true}}}), do: :ok
  def ensure_admin(_socket), do: {:error, "Solo un administrador puede realizar esta acción."}

  def save_enfermedad(socket, :new, params) do
    normalized = normalize_boolean_flags(params)

    with :ok <- ensure_admin(socket),
         {:ok, %EnfermedadResponseDTO{} = created} <- command_port().create_enfermedad(normalized) do
      socket
      |> EnfermedadesLiveHelper.load_enfermedades()
      |> put_flash(:info, "Enfermedad #{created.nombre} creada correctamente.")
      |> push_patch(to: ~p"/enfermedades")
    else
      {:error, err} -> form_error(socket, normalized, err)
    end
  end

  def save_enfermedad(socket, :edit, params) do
    normalized = normalize_boolean_flags(params)

    with :ok <- ensure_admin(socket),
         {:ok, %EnfermedadResponseDTO{} = updated} <-
           command_port().update_enfermedad(socket.assigns.selected_enfermedad.id, normalized) do
      socket
      |> stream_insert(:enfermedades, updated)
      |> put_flash(:info, "Enfermedad #{updated.nombre} actualizada correctamente.")
      |> push_patch(to: ~p"/enfermedades")
    else
      {:error, err} -> form_error(socket, normalized, err)
    end
  end

  def delete_enfermedad(socket, id) do
    with :ok <- ensure_admin(socket),
         :ok <- command_port().delete_enfermedad(id) do
      updated_socket =
        socket
        |> EnfermedadesLiveHelper.load_enfermedades()
        |> put_flash(:info, "Enfermedad eliminada correctamente.")

      if selected_deleted?(updated_socket.assigns.selected_enfermedad, id) do
        push_patch(updated_socket, to: ~p"/enfermedades")
      else
        updated_socket
      end
    else
      {:error, err} -> put_flash(socket, :error, EnfermedadesLiveHelper.format_error(err))
    end
  end

  defp normalize_boolean_flags(params) when is_map(params) do
    Enum.reduce(@boolean_keys, params, fn key, acc ->
      case Map.fetch(acc, key) do
        {:ok, value} -> Map.put(acc, key, parse_checkbox_boolean(value))
        :error -> acc
      end
    end)
  end

  defp parse_checkbox_boolean(value) when is_boolean(value), do: value
  defp parse_checkbox_boolean(value) when value in ["true", "1", "on"], do: true
  defp parse_checkbox_boolean(value) when value in ["false", "0", "", nil], do: false
  defp parse_checkbox_boolean(value), do: value

  defp form_error(socket, params, err) do
    assign(socket,
      enfermedad_form: to_form(params, as: :enfermedad),
      form_error: EnfermedadesLiveHelper.format_error(err)
    )
  end

  defp selected_deleted?(%EnfermedadResponseDTO{id: sel_id}, id) do
    to_string(sel_id) == to_string(id)
  end

  defp selected_deleted?(_, _id), do: false

  defp command_port do
    Application.get_env(
      :enfermedades_app,
      :enfermedad_command_port,
      EnfermedadApplicationService
    )
  end
end
