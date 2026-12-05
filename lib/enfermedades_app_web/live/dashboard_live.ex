defmodule EnfermedadesAppWeb.DashboardLive do
  @moduledoc """
  Authenticated main navigation shell and overview workspace for testing
  Users, Enfermedades CRUDL features, and OpenAPI endpoints.
  """

  use EnfermedadesAppWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_params(_params, _uri, socket) do
    {page_title, active_nav} = section_meta(socket.assigns.live_action)

    {:noreply,
     assign(socket,
       page_title: page_title,
       active_nav: active_nav
     )}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} active_nav={@active_nav}>
      <section id="dashboard-shell" class="space-y-8">
        <div class="flex flex-col gap-4 rounded-2xl border border-slate-200 bg-white p-6 shadow-sm sm:flex-row sm:items-center sm:justify-between dark:border-slate-800 dark:bg-slate-900">
          <div>
            <span class="inline-flex items-center gap-1.5 rounded-full bg-teal-50 px-3 py-1 text-xs font-semibold text-teal-700 dark:bg-teal-950/60 dark:text-teal-300">
              <.icon name="hero-check-badge" class="size-3.5" /> Sesión autenticada con JWT
            </span>
            <h1 class="mt-3 text-2xl font-bold tracking-tight text-slate-900 dark:text-white">
              Hola, {@current_scope.current_user.name}
            </h1>
            <p class="mt-1 text-sm text-slate-600 dark:text-slate-400">
              {@current_scope.current_user.email} · Rol:
              <span class="font-semibold text-slate-800 dark:text-slate-200">
                {@current_scope.current_user.role_label ||
                  Atom.to_string(@current_scope.current_user.role)}
              </span>
            </p>
          </div>

          <div class="flex flex-wrap items-center gap-2.5">
            <.link
              id="dashboard-go-enfermedades"
              navigate={~p"/enfermedades"}
              class="inline-flex items-center gap-2 rounded-xl bg-teal-600 px-4 py-2 text-sm font-semibold text-white shadow-sm transition-colors hover:bg-teal-500"
            >
              <.icon name="hero-clipboard-document-list" class="size-4" /> Enfermedades
            </.link>

            <.link
              id="dashboard-go-users"
              navigate={~p"/users"}
              class="inline-flex items-center gap-2 rounded-xl border border-slate-200 bg-white px-4 py-2 text-sm font-semibold text-slate-700 transition-colors hover:bg-slate-50 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-200 dark:hover:bg-slate-700"
            >
              <.icon name="hero-users" class="size-4" /> Usuarios
            </.link>
          </div>
        </div>

        <%= cond do %>
          <% @live_action == :enfermedades -> %>
            <div
              id="section-enfermedades-placeholder"
              class="rounded-2xl border border-dashed border-slate-300 bg-white p-8 text-center dark:border-slate-700 dark:bg-slate-900"
            >
              <.icon name="hero-beaker" class="mx-auto size-10 text-teal-600 dark:text-teal-400" />
              <h2 class="mt-3 text-lg font-semibold text-slate-900 dark:text-white">
                Módulo LiveView de Enfermedades
              </h2>
              <p class="mx-auto mt-1 max-w-lg text-sm text-slate-600 dark:text-slate-400">
                Shell de navegación activo. La vista CRUDL completa de Enfermedades se conectará en la rama <code class="rounded bg-slate-100 px-1.5 py-0.5 text-xs dark:bg-slate-800">web/liveview-enfermedades-crudl</code>.
              </p>
            </div>
          <% @live_action == :users -> %>
            <div
              id="section-users-placeholder"
              class="rounded-2xl border border-dashed border-slate-300 bg-white p-8 text-center dark:border-slate-700 dark:bg-slate-900"
            >
              <.icon name="hero-users" class="mx-auto size-10 text-teal-600 dark:text-teal-400" />
              <h2 class="mt-3 text-lg font-semibold text-slate-900 dark:text-white">
                Módulo LiveView de Usuarios
              </h2>
              <p class="mx-auto mt-1 max-w-lg text-sm text-slate-600 dark:text-slate-400">
                Shell de navegación activo. La vista CRUDL completa de Usuarios se conectará en la rama <code class="rounded bg-slate-100 px-1.5 py-0.5 text-xs dark:bg-slate-800">web/liveview-users-crudl</code>.
              </p>
            </div>
          <% true -> %>
            <div class="grid gap-6 md:grid-cols-3">
              <div
                id="dashboard-card-enfermedades"
                class="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm transition-shadow hover:shadow-md dark:border-slate-800 dark:bg-slate-900"
              >
                <div class="flex size-10 items-center justify-center rounded-xl bg-teal-50 text-teal-600 dark:bg-teal-950/60 dark:text-teal-400">
                  <.icon name="hero-clipboard-document-list" class="size-5" />
                </div>
                <h2 class="mt-4 text-base font-semibold text-slate-900 dark:text-white">
                  Catálogo de Enfermedades
                </h2>
                <p class="mt-1 text-sm text-slate-600 dark:text-slate-400">
                  Consulta, filtrado por gravedad/POS/contagio y gestión CRUDL.
                </p>
                <.link
                  navigate={~p"/enfermedades"}
                  class="mt-4 inline-flex items-center gap-1 text-xs font-semibold text-teal-600 hover:text-teal-500 dark:text-teal-400"
                >
                  Ir a Enfermedades <.icon name="hero-arrow-right" class="size-3.5" />
                </.link>
              </div>

              <div
                id="dashboard-card-users"
                class="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm transition-shadow hover:shadow-md dark:border-slate-800 dark:bg-slate-900"
              >
                <div class="flex size-10 items-center justify-center rounded-xl bg-indigo-50 text-indigo-600 dark:bg-indigo-950/60 dark:text-indigo-400">
                  <.icon name="hero-users" class="size-5" />
                </div>
                <h2 class="mt-4 text-base font-semibold text-slate-900 dark:text-white">
                  Gestión de Usuarios
                </h2>
                <p class="mt-1 text-sm text-slate-600 dark:text-slate-400">
                  Administración de cuentas, roles RBAC, activación y contraseñas.
                </p>
                <.link
                  navigate={~p"/users"}
                  class="mt-4 inline-flex items-center gap-1 text-xs font-semibold text-indigo-600 hover:text-indigo-500 dark:text-indigo-400"
                >
                  Ir a Usuarios <.icon name="hero-arrow-right" class="size-3.5" />
                </.link>
              </div>

              <div
                id="dashboard-card-api"
                class="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm transition-shadow hover:shadow-md dark:border-slate-800 dark:bg-slate-900"
              >
                <div class="flex size-10 items-center justify-center rounded-xl bg-amber-50 text-amber-600 dark:bg-amber-950/60 dark:text-amber-400">
                  <.icon name="hero-code-bracket-square" class="size-5" />
                </div>
                <h2 class="mt-4 text-base font-semibold text-slate-900 dark:text-white">
                  REST API & OpenAPI
                </h2>
                <p class="mt-1 text-sm text-slate-600 dark:text-slate-400">
                  Documentación interactiva Swagger UI para endpoints Users y Enfermedades.
                </p>
                <a
                  href={~p"/swaggerui"}
                  target="_blank"
                  rel="noopener noreferrer"
                  class="mt-4 inline-flex items-center gap-1 text-xs font-semibold text-amber-600 hover:text-amber-500 dark:text-amber-400"
                >
                  Abrir Swagger UI <.icon name="hero-arrow-top-right-on-square" class="size-3.5" />
                </a>
              </div>
            </div>
        <% end %>
      </section>
    </Layouts.app>
    """
  end

  defp section_meta(:enfermedades), do: {"Enfermedades", :enfermedades}
  defp section_meta(:users), do: {"Usuarios", :users}
  defp section_meta(_index), do: {"Panel principal", :dashboard}
end
