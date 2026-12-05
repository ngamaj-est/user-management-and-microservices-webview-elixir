defmodule EnfermedadesAppWeb.UsersLiveHelper do
  @moduledoc """
  Shared query, filter, pagination, and state initialization helpers for `UsersLive`.
  """

  use EnfermedadesAppWeb, :verified_routes

  import Phoenix.Component, only: [assign: 2, to_form: 2]
  import Phoenix.LiveView, only: [put_flash: 3, push_patch: 2, stream: 4]

  alias EnfermedadesApp.Application.Users.DTOs.{UserListResponseDTO, UserResponseDTO}
  alias EnfermedadesApp.Application.Users.Services.UserApplicationService

  @default_per_page 10
  @default_filters %{
    "search" => "",
    "status" => "",
    "role" => "",
    "page" => 1,
    "per_page" => @default_per_page
  }
  @default_new_user %{
    "name" => "",
    "email" => "",
    "password" => "",
    "role" => "user",
    "status" => "active"
  }

  def default_filters, do: @default_filters
  def default_new_user, do: @default_new_user

  def init_assigns(socket) do
    socket
    |> assign(
      page_title: "Usuarios",
      active_nav: :users,
      filter_params: @default_filters,
      filter_form: to_form(@default_filters, as: :filters),
      lookup_form: to_form(%{"email" => ""}, as: :lookup),
      selected_user: nil,
      user_form: nil,
      password_form: nil,
      form_error: nil
    )
    |> load_users()
  end

  def with_user(socket, id, on_ok) do
    case query_port().get_user_by_id(id) do
      {:ok, %UserResponseDTO{} = user} ->
        on_ok.(socket, user)

      {:error, err} ->
        socket
        |> put_flash(:error, format_error(err))
        |> push_patch(to: ~p"/users")
    end
  end

  def edit_attrs(%UserResponseDTO{} = user) do
    %{
      "name" => user.name,
      "email" => user.email,
      "role" => Atom.to_string(user.role),
      "status" => Atom.to_string(user.status)
    }
  end

  def apply_filters(socket, filters) do
    socket
    |> assign(filter_params: filters, filter_form: to_form(filters, as: :filters))
    |> load_users()
  end

  def load_users(socket) do
    case query_port().list_users(socket.assigns.filter_params) do
      {:ok, %UserListResponseDTO{} = res} ->
        total_pages =
          if res.total > 0 and res.per_page > 0, do: ceil(res.total / res.per_page), else: 0

        socket
        |> assign_list_meta(res.total, res.page, res.per_page, total_pages, res.items == [])
        |> stream(:users, res.items, reset: true)

      {:error, err} ->
        socket
        |> assign_list_meta(0, 1, @default_per_page, 0, true)
        |> stream(:users, [], reset: true)
        |> put_flash(:error, format_error(err))
    end
  end

  def lookup_by_email(socket, email) do
    case query_port().get_user_by_email(email) do
      {:ok, %UserResponseDTO{id: id}} ->
        socket
        |> assign(lookup_form: to_form(%{"email" => ""}, as: :lookup))
        |> push_patch(to: ~p"/users/#{id}")

      {:error, err} ->
        socket
        |> assign(lookup_form: to_form(%{"email" => email}, as: :lookup))
        |> put_flash(:error, format_error(err))
    end
  end

  def parse_int(val, _default) when is_integer(val), do: val

  def parse_int(val, default) when is_binary(val) do
    with({parsed, ""} <- Integer.parse(val), do: parsed, else: (_ -> default))
  end

  def parse_int(_val, default), do: default

  def format_error(err) when is_exception(err), do: Exception.message(err)
  def format_error(err) when is_binary(err), do: err
  def format_error(_), do: "Ocurrió un error al procesar la operación."

  defp assign_list_meta(socket, total, page, per_page, total_pages, empty?) do
    assign(socket,
      total_count: total,
      page: page,
      per_page: per_page,
      total_pages: total_pages,
      users_empty?: empty?
    )
  end

  defp query_port do
    Application.get_env(:enfermedades_app, :user_query_port, UserApplicationService)
  end
end
