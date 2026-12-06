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
        <div class="flex flex-col gap-4 rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-6 shadow-sm sm:flex-row sm:items-center sm:justify-between dark:border-[#549F93]/30 dark:bg-[#63264A]/35">
          <div>
            <span class="inline-flex items-center gap-1.5 rounded-full bg-[#549F93]/15 px-3 py-1 text-xs font-semibold text-[#235789] dark:bg-[#549F93]/25 dark:text-[#fdfffc]">
              <.icon name="hero-check-badge" class="size-3.5 text-[#549F93]" />
              Sesión autenticada con JWT
            </span>
            <h1 class="mt-3 text-2xl font-bold tracking-tight text-[#3D0B37] dark:text-[#fdfffc]">
              Hola, {@current_scope.current_user.name}
            </h1>
            <p class="mt-1 text-sm text-[#63264A] dark:text-[#fdfffc]/80">
              {@current_scope.current_user.email} · Rol:
              <span class="font-semibold text-[#235789] dark:text-[#549F93]">
                {@current_scope.current_user.role_label ||
                  Atom.to_string(@current_scope.current_user.role)}
              </span>
            </p>
          </div>

          <div class="flex flex-wrap items-center gap-2.5">
            <.link
              id="dashboard-go-enfermedades"
              navigate={~p"/enfermedades"}
              class="inline-flex items-center gap-2 rounded-xl bg-[#235789] px-4 py-2 text-sm font-semibold text-[#fdfffc] shadow-sm transition-colors hover:bg-[#549F93]"
            >
              <.icon name="hero-clipboard-document-list" class="size-4" /> Enfermedades
            </.link>

            <.link
              :if={@current_scope.admin?}
              id="dashboard-go-users"
              navigate={~p"/users"}
              class="inline-flex items-center gap-2 rounded-xl border border-[#235789]/25 bg-[#fdfffc] px-4 py-2 text-sm font-semibold text-[#3D0B37] transition-colors hover:bg-[#549F93]/10 dark:border-[#549F93]/35 dark:bg-[#3D0B37]/60 dark:text-[#fdfffc] dark:hover:bg-[#63264A]"
            >
              <.icon name="hero-users" class="size-4" /> Usuarios
            </.link>
          </div>
        </div>

        <%= cond do %>
          <% @live_action == :enfermedades -> %>
            <div
              id="section-enfermedades-placeholder"
              class="rounded-2xl border border-dashed border-[#549F93]/50 bg-[#fdfffc] p-8 text-center dark:border-[#549F93]/40 dark:bg-[#63264A]/30"
            >
              <.icon name="hero-beaker" class="mx-auto size-10 text-[#549F93]" />
              <h2 class="mt-3 text-lg font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
                Módulo LiveView de Enfermedades
              </h2>
              <p class="mx-auto mt-1 max-w-lg text-sm text-[#63264A] dark:text-[#fdfffc]/80">
                Shell de navegación activo. La vista CRUDL completa de Enfermedades se conectará en la rama <code class="rounded bg-[#235789]/10 px-1.5 py-0.5 text-xs text-[#235789] dark:bg-[#3D0B37] dark:text-[#549F93]">web/liveview-enfermedades-crudl</code>.
              </p>
            </div>
          <% @live_action == :users -> %>
            <div
              id="section-users-placeholder"
              class="rounded-2xl border border-dashed border-[#235789]/40 bg-[#fdfffc] p-8 text-center dark:border-[#549F93]/40 dark:bg-[#63264A]/30"
            >
              <.icon name="hero-users" class="mx-auto size-10 text-[#235789] dark:text-[#549F93]" />
              <h2 class="mt-3 text-lg font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
                Módulo LiveView de Usuarios
              </h2>
              <p class="mx-auto mt-1 max-w-lg text-sm text-[#63264A] dark:text-[#fdfffc]/80">
                Shell de navegación activo. La vista CRUDL completa de Usuarios se conectará en la rama <code class="rounded bg-[#235789]/10 px-1.5 py-0.5 text-xs text-[#235789] dark:bg-[#3D0B37] dark:text-[#549F93]">web/liveview-users-crudl</code>.
              </p>
            </div>
          <% true -> %>
            <div class={[
              "grid gap-6",
              if(@current_scope.admin?, do: "md:grid-cols-2", else: "md:grid-cols-1")
            ]}>
              <div
                id="dashboard-card-enfermedades"
                class="rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-6 shadow-sm transition-shadow hover:shadow-md dark:border-[#549F93]/30 dark:bg-[#63264A]/35"
              >
                <div class="flex size-10 items-center justify-center rounded-xl bg-[#549F93]/15 text-[#549F93] dark:bg-[#549F93]/25">
                  <.icon name="hero-clipboard-document-list" class="size-5" />
                </div>
                <h2 class="mt-4 text-base font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
                  Catálogo de Enfermedades
                </h2>
                <p class="mt-1 text-sm text-[#63264A] dark:text-[#fdfffc]/80">
                  Consulta, filtrado por gravedad/POS/contagio y gestión CRUDL.
                </p>
                <.link
                  navigate={~p"/enfermedades"}
                  class="mt-4 inline-flex items-center gap-1 text-xs font-semibold text-[#235789] hover:text-[#549F93] dark:text-[#549F93] dark:hover:text-[#fdfffc]"
                >
                  Ir a Enfermedades <.icon name="hero-arrow-right" class="size-3.5" />
                </.link>
              </div>

              <div
                :if={@current_scope.admin?}
                id="dashboard-card-users"
                class="rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-6 shadow-sm transition-shadow hover:shadow-md dark:border-[#549F93]/30 dark:bg-[#63264A]/35"
              >
                <div class="flex size-10 items-center justify-center rounded-xl bg-[#235789]/10 text-[#235789] dark:bg-[#235789]/40 dark:text-[#fdfffc]">
                  <.icon name="hero-users" class="size-5" />
                </div>
                <h2 class="mt-4 text-base font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
                  Gestión de Usuarios
                </h2>
                <p class="mt-1 text-sm text-[#63264A] dark:text-[#fdfffc]/80">
                  Administración de cuentas, roles RBAC, activación y contraseñas.
                </p>
                <.link
                  navigate={~p"/users"}
                  class="mt-4 inline-flex items-center gap-1 text-xs font-semibold text-[#235789] hover:text-[#549F93] dark:text-[#549F93] dark:hover:text-[#fdfffc]"
                >
                  Ir a Usuarios <.icon name="hero-arrow-right" class="size-3.5" />
                </.link>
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
