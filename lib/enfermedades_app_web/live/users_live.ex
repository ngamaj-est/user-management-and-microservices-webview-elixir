defmodule EnfermedadesAppWeb.UsersLive do
  @moduledoc """
  LiveView interface for Users CRUDL, email lookup, account lifecycle, and
  password management via `UserCommandPort` and `UserQueryPort`.
  """

  use EnfermedadesAppWeb, :live_view

  alias EnfermedadesAppWeb.Users.{
    DetailComponents,
    FormComponents,
    HeaderFiltersComponents,
    TableComponents
  }

  alias EnfermedadesAppWeb.{UsersLiveActions, UsersLiveHelper}

  @impl true
  def mount(_params, _session, socket), do: {:ok, UsersLiveHelper.init_assigns(socket)}

  @impl true
  def handle_params(params, _uri, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :index, _params) do
    assign(socket,
      page_title: "Usuarios",
      selected_user: nil,
      user_form: nil,
      password_form: nil,
      form_error: nil
    )
  end

  defp apply_action(socket, :new, _params) do
    assign(socket,
      page_title: "Nuevo usuario",
      selected_user: nil,
      user_form: to_form(UsersLiveHelper.default_new_user(), as: :user),
      password_form: nil,
      form_error: nil
    )
  end

  defp apply_action(socket, :show, %{"id" => id}) do
    UsersLiveHelper.with_user(socket, id, fn s, user ->
      assign(s,
        page_title: user.name,
        selected_user: user,
        user_form: nil,
        password_form: nil,
        form_error: nil
      )
    end)
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    UsersLiveHelper.with_user(socket, id, fn s, user ->
      assign(s,
        page_title: "Editar #{user.name}",
        selected_user: user,
        user_form: to_form(UsersLiveHelper.edit_attrs(user), as: :user),
        password_form: nil,
        form_error: nil
      )
    end)
  end

  defp apply_action(socket, :password, %{"id" => id}) do
    UsersLiveHelper.with_user(socket, id, fn s, user ->
      assign(s,
        page_title: "Cambiar contraseña · #{user.name}",
        selected_user: user,
        user_form: nil,
        password_form: to_form(%{"current_password" => "", "new_password" => ""}, as: :password),
        form_error: nil
      )
    end)
  end

  @impl true
  def handle_event("filter", %{"filters" => filters}, socket) do
    updated = socket.assigns.filter_params |> Map.merge(filters) |> Map.put("page", 1)
    {:noreply, UsersLiveHelper.apply_filters(socket, updated)}
  end

  def handle_event("reset_filters", _params, socket) do
    {:noreply, UsersLiveHelper.apply_filters(socket, UsersLiveHelper.default_filters())}
  end

  def handle_event("paginate", %{"page" => page}, socket) do
    next_page = max(UsersLiveHelper.parse_int(page, 1), 1)
    updated = Map.put(socket.assigns.filter_params, "page", next_page)
    {:noreply, UsersLiveHelper.apply_filters(socket, updated)}
  end

  def handle_event("lookup_by_email", %{"lookup" => %{"email" => email}}, socket) do
    {:noreply, UsersLiveHelper.lookup_by_email(socket, email)}
  end

  def handle_event("validate_user", %{"user" => params}, socket) do
    {:noreply, assign(socket, user_form: to_form(params, as: :user), form_error: nil)}
  end

  def handle_event("save_user", %{"user" => params}, socket) do
    {:noreply, UsersLiveActions.save_user(socket, socket.assigns.live_action, params)}
  end

  def handle_event("validate_password", %{"password" => params}, socket) do
    {:noreply, assign(socket, password_form: to_form(params, as: :password), form_error: nil)}
  end

  def handle_event("save_password", %{"password" => params}, socket) do
    {:noreply, UsersLiveActions.save_password(socket, params)}
  end

  def handle_event("activate", %{"id" => id}, socket) do
    {:noreply, UsersLiveActions.toggle_status(socket, id, :activate_user, "activado")}
  end

  def handle_event("deactivate", %{"id" => id}, socket) do
    {:noreply, UsersLiveActions.toggle_status(socket, id, :deactivate_user, "desactivado")}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    {:noreply, UsersLiveActions.delete_user(socket, id)}
  end
end
