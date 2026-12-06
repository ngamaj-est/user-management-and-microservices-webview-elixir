defmodule EnfermedadesAppWeb.Users.HeaderFiltersComponents do
  @moduledoc """
  Header, filter bar, and exact email lookup components for `UsersLive`.
  """

  use EnfermedadesAppWeb, :html

  @role_options [Admin: "admin", User: "user", Estudiante: "estudiante"]
  @status_options [Active: "active", Inactive: "inactive"]

  attr :total_count, :integer, required: true
  attr :admin?, :boolean, required: true

  def page_header(assigns) do
    ~H"""
    <div class="flex flex-col gap-4 rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-6 shadow-sm sm:flex-row sm:items-center sm:justify-between dark:border-[#549F93]/30 dark:bg-[#63264A]/35">
      <div>
        <h1 class="text-2xl font-bold tracking-tight text-[#3D0B37] dark:text-[#fdfffc]">
          Gestión de Usuarios
        </h1>
        <p class="mt-1 text-sm text-[#63264A] dark:text-[#fdfffc]/80">
          CRUDL completo, roles RBAC, activación/desactivación y cambio de contraseña.
        </p>
      </div>

      <div class="flex flex-wrap items-center gap-3">
        <span
          id="users-total-badge"
          class="inline-flex items-center gap-1.5 rounded-full bg-[#549F93]/15 px-3 py-1 text-xs font-semibold text-[#235789] dark:bg-[#549F93]/25 dark:text-[#fdfffc]"
        >
          Total: {@total_count}
        </span>

        <.link
          :if={@admin?}
          id="new-user-button"
          patch={~p"/users/new"}
          class="inline-flex items-center gap-2 rounded-xl bg-[#235789] px-4 py-2 text-sm font-semibold text-[#fdfffc] shadow-sm transition-colors hover:bg-[#549F93]"
        >
          <.icon name="hero-user-plus" class="size-4" /> Nuevo usuario
        </.link>
      </div>
    </div>
    """
  end

  attr :filter_form, Phoenix.HTML.Form, required: true
  attr :lookup_form, Phoenix.HTML.Form, required: true

  def filters_bar(assigns) do
    assigns =
      assigns
      |> assign(:status_options, [{"Todos", ""} | @status_options])
      |> assign(:role_options, [{"Todos", ""} | @role_options])

    ~H"""
    <div class="grid gap-4 lg:grid-cols-3">
      <div class="lg:col-span-2 rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-4 shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35">
        <.form
          for={@filter_form}
          id="users-filter-form"
          phx-change="filter"
          phx-submit="filter"
          class="grid gap-3 sm:grid-cols-4 items-end"
        >
          <div class="sm:col-span-2">
            <.input
              field={@filter_form[:search]}
              id="users-filter-search"
              type="search"
              label="Buscar"
              placeholder="Nombre o email..."
            />
          </div>
          <div>
            <.input
              field={@filter_form[:status]}
              id="users-filter-status"
              type="select"
              label="Estado"
              options={@status_options}
            />
          </div>
          <div>
            <.input
              field={@filter_form[:role]}
              id="users-filter-role"
              type="select"
              label="Rol"
              options={@role_options}
            />
          </div>
        </.form>

        <div class="mt-2 flex justify-end">
          <button
            id="users-reset-filters-btn"
            type="button"
            phx-click="reset_filters"
            class="inline-flex cursor-pointer items-center gap-1 text-xs font-medium text-[#235789] hover:text-[#549F93] dark:text-[#549F93] dark:hover:text-[#fdfffc]"
          >
            <.icon name="hero-arrow-path" class="size-3.5" /> Limpiar filtros
          </button>
        </div>
      </div>

      <div class="rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-4 shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35">
        <.form
          for={@lookup_form}
          id="user-lookup-email-form"
          phx-submit="lookup_by_email"
          class="flex flex-col gap-2"
        >
          <.input
            field={@lookup_form[:email]}
            id="user-lookup-email-input"
            type="email"
            label="Búsqueda exacta por email"
            placeholder="admin@crud.com"
            required
          />
          <button
            id="user-lookup-email-btn"
            type="submit"
            class="inline-flex cursor-pointer items-center justify-center gap-1.5 rounded-xl border border-[#235789]/25 bg-[#549F93]/10 px-3 py-2 text-xs font-semibold text-[#235789] transition-colors hover:bg-[#549F93]/20 dark:border-[#549F93]/35 dark:bg-[#3D0B37]/60 dark:text-[#fdfffc] dark:hover:bg-[#549F93]/30"
          >
            <.icon name="hero-magnifying-glass" class="size-4" /> Consultar por email
          </button>
        </.form>
      </div>
    </div>
    """
  end
end
