defmodule EnfermedadesAppWeb.EnfermedadesLive do
  @moduledoc """
  LiveView interface for Enfermedades CRUDL management, filtering, pagination,
  and exact name lookup via `EnfermedadCommandPort` and `EnfermedadQueryPort`.
  """

  use EnfermedadesAppWeb, :live_view

  alias EnfermedadesAppWeb.Enfermedades.{
    DetailComponents,
    FormComponents,
    HeaderFiltersComponents,
    TableComponents
  }

  alias EnfermedadesAppWeb.{EnfermedadesLiveActions, EnfermedadesLiveHelper}

  @impl true
  def mount(_params, _session, socket), do: {:ok, EnfermedadesLiveHelper.init_assigns(socket)}

  @impl true
  def handle_params(params, _uri, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, _params) do
    assign(socket,
      page_title: "Enfermedades",
      selected_enfermedad: nil,
      enfermedad_form: nil,
      form_error: nil
    )
  end

  defp apply_action(socket, :new, _params) do
    case EnfermedadesLiveActions.ensure_admin(socket) do
      :ok ->
        assign(socket,
          page_title: "Nueva enfermedad",
          selected_enfermedad: nil,
          enfermedad_form: to_form(EnfermedadesLiveHelper.default_new_attrs(), as: :enfermedad),
          form_error: nil
        )

      {:error, msg} ->
        socket |> put_flash(:error, msg) |> push_patch(to: ~p"/enfermedades")
    end
  end

  defp apply_action(socket, :show, %{"id" => id}) do
    EnfermedadesLiveHelper.with_enfermedad(socket, id, fn s, item ->
      assign(s,
        page_title: item.nombre,
        selected_enfermedad: item,
        enfermedad_form: nil,
        form_error: nil
      )
    end)
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    case EnfermedadesLiveActions.ensure_admin(socket) do
      :ok ->
        EnfermedadesLiveHelper.with_enfermedad(socket, id, fn s, item ->
          assign(s,
            page_title: "Editar #{item.nombre}",
            selected_enfermedad: item,
            enfermedad_form: to_form(EnfermedadesLiveHelper.edit_attrs(item), as: :enfermedad),
            form_error: nil
          )
        end)

      {:error, msg} ->
        socket |> put_flash(:error, msg) |> push_patch(to: ~p"/enfermedades")
    end
  end

  @impl true
  def handle_event("filter", %{"filters" => filters}, socket) do
    updated = socket.assigns.filter_params |> Map.merge(filters) |> Map.put("page", 1)
    {:noreply, EnfermedadesLiveHelper.apply_filters(socket, updated)}
  end

  def handle_event("reset_filters", _params, socket) do
    {:noreply,
     EnfermedadesLiveHelper.apply_filters(socket, EnfermedadesLiveHelper.default_filters())}
  end

  def handle_event("paginate", %{"page" => page}, socket) do
    next_page = max(EnfermedadesLiveHelper.parse_int(page, 1), 1)
    updated = Map.put(socket.assigns.filter_params, "page", next_page)
    {:noreply, EnfermedadesLiveHelper.apply_filters(socket, updated)}
  end

  def handle_event("lookup_by_nombre", %{"lookup" => %{"nombre" => nombre}}, socket) do
    {:noreply, EnfermedadesLiveHelper.lookup_by_nombre(socket, nombre)}
  end

  def handle_event("validate_enfermedad", %{"enfermedad" => params}, socket) do
    {:noreply,
     assign(socket,
       enfermedad_form: to_form(params, as: :enfermedad),
       form_error: nil
     )}
  end

  def handle_event("save_enfermedad", %{"enfermedad" => params}, socket) do
    {:noreply,
     EnfermedadesLiveActions.save_enfermedad(socket, socket.assigns.live_action, params)}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    {:noreply, EnfermedadesLiveActions.delete_enfermedad(socket, id)}
  end
end
