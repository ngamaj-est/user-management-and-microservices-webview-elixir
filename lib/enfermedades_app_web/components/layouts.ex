defmodule EnfermedadesAppWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use EnfermedadesAppWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout with the main navigation shell.

  ## Examples

      <Layouts.app flash={@flash} current_scope={@current_scope} active_nav={:dashboard}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current authenticated scope map containing :current_user"

  attr :active_nav, :atom,
    default: nil,
    doc: "highlights the active navigation item (:dashboard, :enfermedades, :users)"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-50 text-slate-900 dark:bg-slate-950 dark:text-slate-100 transition-colors">
      <header
        id="main-nav"
        class="sticky top-0 z-40 border-b border-slate-200/80 bg-white/90 backdrop-blur-md dark:border-slate-800 dark:bg-slate-900/90"
      >
        <div class="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
          <div class="flex items-center gap-6">
            <.link
              id="nav-brand-link"
              navigate={~p"/"}
              class="group flex items-center gap-2.5 text-slate-900 dark:text-white"
            >
              <span class="flex size-9 items-center justify-center rounded-xl bg-teal-600 text-white shadow-sm transition-transform group-hover:scale-105">
                <.icon name="hero-heart" class="size-5" />
              </span>
              <div class="flex flex-col leading-none">
                <span class="text-sm font-bold tracking-tight">EnfermedadesApp</span>
                <span class="text-[11px] font-medium text-slate-500 dark:text-slate-400">
                  Gestión Clínica & CRUDL
                </span>
              </div>
            </.link>

            <%= if authenticated_user(@current_scope) do %>
              <nav aria-label="Navegación principal" class="hidden md:flex items-center gap-1">
                <.link
                  id="nav-dashboard-link"
                  navigate={~p"/"}
                  class={[
                    "inline-flex items-center gap-2 rounded-lg px-3 py-2 text-sm font-medium transition-colors",
                    if(@active_nav == :dashboard,
                      do: "bg-teal-50 text-teal-700 dark:bg-teal-950/60 dark:text-teal-300",
                      else:
                        "text-slate-600 hover:bg-slate-100 hover:text-slate-900 dark:text-slate-300 dark:hover:bg-slate-800 dark:hover:text-white"
                    )
                  ]}
                >
                  <.icon name="hero-squares-2x2" class="size-4" /> Panel
                </.link>

                <.link
                  id="nav-enfermedades-link"
                  navigate={~p"/enfermedades"}
                  class={[
                    "inline-flex items-center gap-2 rounded-lg px-3 py-2 text-sm font-medium transition-colors",
                    if(@active_nav == :enfermedades,
                      do: "bg-teal-50 text-teal-700 dark:bg-teal-950/60 dark:text-teal-300",
                      else:
                        "text-slate-600 hover:bg-slate-100 hover:text-slate-900 dark:text-slate-300 dark:hover:bg-slate-800 dark:hover:text-white"
                    )
                  ]}
                >
                  <.icon name="hero-clipboard-document-list" class="size-4" /> Enfermedades
                </.link>

                <.link
                  id="nav-users-link"
                  navigate={~p"/users"}
                  class={[
                    "inline-flex items-center gap-2 rounded-lg px-3 py-2 text-sm font-medium transition-colors",
                    if(@active_nav == :users,
                      do: "bg-teal-50 text-teal-700 dark:bg-teal-950/60 dark:text-teal-300",
                      else:
                        "text-slate-600 hover:bg-slate-100 hover:text-slate-900 dark:text-slate-300 dark:hover:bg-slate-800 dark:hover:text-white"
                    )
                  ]}
                >
                  <.icon name="hero-users" class="size-4" /> Usuarios
                </.link>
              </nav>
            <% end %>
          </div>

          <div class="flex items-center gap-3">
            <a
              id="nav-swagger-link"
              href={~p"/swaggerui"}
              target="_blank"
              rel="noopener noreferrer"
              class="hidden sm:inline-flex items-center gap-1.5 rounded-lg border border-slate-200 px-3 py-1.5 text-xs font-semibold text-slate-700 transition-colors hover:bg-slate-100 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
            >
              <.icon name="hero-code-bracket-square" class="size-4 text-teal-600 dark:text-teal-400" />
              Swagger API
            </a>

            <.theme_toggle />

            <%= if user = authenticated_user(@current_scope) do %>
              <div
                id="nav-user-badge"
                class="hidden sm:flex items-center gap-2 rounded-xl border border-slate-200 bg-slate-50 px-3 py-1.5 dark:border-slate-700 dark:bg-slate-800/70"
              >
                <span class="flex size-6 items-center justify-center rounded-full bg-teal-600/15 text-xs font-bold text-teal-700 dark:bg-teal-400/20 dark:text-teal-300">
                  {String.first(user.name || "U") |> String.upcase()}
                </span>
                <div class="flex flex-col leading-tight">
                  <span class="text-xs font-semibold text-slate-800 dark:text-slate-100">
                    {user.name}
                  </span>
                  <span class="text-[10px] font-medium uppercase tracking-wider text-teal-700 dark:text-teal-400">
                    {user.role_label || Atom.to_string(user.role)}
                  </span>
                </div>
              </div>

              <.link
                id="logout-button"
                href={~p"/session"}
                method="delete"
                class="inline-flex items-center gap-1.5 rounded-lg bg-slate-900 px-3 py-2 text-xs font-semibold text-white shadow-sm transition-all hover:bg-slate-700 dark:bg-slate-100 dark:text-slate-900 dark:hover:bg-slate-300"
              >
                <.icon name="hero-arrow-right-on-rectangle" class="size-4" /> Salir
              </.link>
            <% else %>
              <.link
                id="nav-login-link"
                navigate={~p"/login"}
                class="inline-flex items-center gap-1.5 rounded-lg bg-teal-600 px-3.5 py-2 text-xs font-semibold text-white shadow-sm transition-all hover:bg-teal-500"
              >
                <.icon name="hero-arrow-left-on-rectangle" class="size-4" /> Iniciar sesión
              </.link>
            <% end %>
          </div>
        </div>

        <%= if authenticated_user(@current_scope) do %>
          <div class="flex md:hidden items-center gap-1 border-t border-slate-200 px-4 py-2 dark:border-slate-800">
            <.link
              navigate={~p"/"}
              class={[
                "flex-1 rounded-lg px-2.5 py-1.5 text-center text-xs font-medium transition-colors",
                if(@active_nav == :dashboard,
                  do: "bg-teal-50 text-teal-700 dark:bg-teal-950/60 dark:text-teal-300",
                  else: "text-slate-600 dark:text-slate-300"
                )
              ]}
            >
              Panel
            </.link>
            <.link
              navigate={~p"/enfermedades"}
              class={[
                "flex-1 rounded-lg px-2.5 py-1.5 text-center text-xs font-medium transition-colors",
                if(@active_nav == :enfermedades,
                  do: "bg-teal-50 text-teal-700 dark:bg-teal-950/60 dark:text-teal-300",
                  else: "text-slate-600 dark:text-slate-300"
                )
              ]}
            >
              Enfermedades
            </.link>
            <.link
              navigate={~p"/users"}
              class={[
                "flex-1 rounded-lg px-2.5 py-1.5 text-center text-xs font-medium transition-colors",
                if(@active_nav == :users,
                  do: "bg-teal-50 text-teal-700 dark:bg-teal-950/60 dark:text-teal-300",
                  else: "text-slate-600 dark:text-slate-300"
                )
              ]}
            >
              Usuarios
            </.link>
          </div>
        <% end %>
      </header>

      <main class="mx-auto max-w-6xl px-4 py-8 sm:px-6 lg:px-8">
        {render_slot(@inner_block)}
      </main>

      <.flash_group flash={@flash} />
    </div>
    """
  end

  defp authenticated_user(%{current_user: %{id: _} = user}), do: user
  defp authenticated_user(_), do: nil

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="relative flex flex-row items-center rounded-full border border-slate-200 bg-slate-100 p-0.5 dark:border-slate-700 dark:bg-slate-800">
      <div class="absolute left-0.5 top-0.5 size-7 rounded-full bg-white shadow-sm transition-all dark:bg-slate-700 [[data-theme=light]_&]:left-[30px] [[data-theme=dark]_&]:left-[58px] [[data-theme-source=system]_&]:!left-0.5" />

      <button
        type="button"
        aria-label="Tema del sistema"
        class="relative z-10 flex size-7 cursor-pointer items-center justify-center rounded-full text-slate-600 hover:text-slate-900 dark:text-slate-300 dark:hover:text-white"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4" />
      </button>

      <button
        type="button"
        aria-label="Tema claro"
        class="relative z-10 flex size-7 cursor-pointer items-center justify-center rounded-full text-slate-600 hover:text-slate-900 dark:text-slate-300 dark:hover:text-white"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4" />
      </button>

      <button
        type="button"
        aria-label="Tema oscuro"
        class="relative z-10 flex size-7 cursor-pointer items-center justify-center rounded-full text-slate-600 hover:text-slate-900 dark:text-slate-300 dark:hover:text-white"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4" />
      </button>
    </div>
    """
  end
end
