defmodule EnfermedadesAppWeb.NavComponents do
  @moduledoc """
  Responsive navigation header and theme toggle components for `Layouts.app/1`.
  """

  use Phoenix.Component
  use Gettext, backend: EnfermedadesAppWeb.Gettext
  use EnfermedadesAppWeb, :verified_routes

  import EnfermedadesAppWeb.CoreComponents, only: [icon: 1]

  alias Phoenix.LiveView.JS

  attr :current_scope, :map, default: nil
  attr :active_nav, :atom, default: nil

  def main_header(assigns) do
    user = authenticated_user(assigns.current_scope)

    assigns =
      assigns
      |> assign(:user, user)
      |> assign(:nav_links, nav_links())

    ~H"""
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

          <nav
            :if={@user}
            aria-label="Navegación principal"
            class="hidden md:flex items-center gap-1"
          >
            <.link
              :for={item <- @nav_links}
              id={item.dom_id}
              navigate={item.to}
              class={[
                "inline-flex items-center gap-2 rounded-lg px-3 py-2 text-sm font-medium transition-colors",
                nav_item_classes(@active_nav == item.key)
              ]}
            >
              <.icon name={item.icon} class="size-4" /> {item.label}
            </.link>
          </nav>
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

          <%= if @user do %>
            <div
              id="nav-user-badge"
              class="hidden sm:flex items-center gap-2 rounded-xl border border-slate-200 bg-slate-50 px-3 py-1.5 dark:border-slate-700 dark:bg-slate-800/70"
            >
              <span class="flex size-6 items-center justify-center rounded-full bg-teal-600/15 text-xs font-bold text-teal-700 dark:bg-teal-400/20 dark:text-teal-300">
                {String.first(@user.name || "U") |> String.upcase()}
              </span>
              <div class="flex flex-col leading-tight">
                <span class="text-xs font-semibold text-slate-800 dark:text-slate-100">
                  {@user.name}
                </span>
                <span class="text-[10px] font-medium uppercase tracking-wider text-teal-700 dark:text-teal-400">
                  {@user.role_label || Atom.to_string(@user.role)}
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

      <div
        :if={@user}
        class="flex md:hidden items-center gap-1 border-t border-slate-200 px-4 py-2 dark:border-slate-800"
      >
        <.link
          :for={item <- @nav_links}
          navigate={item.to}
          class={[
            "flex-1 rounded-lg px-2.5 py-1.5 text-center text-xs font-medium transition-colors",
            nav_item_classes(@active_nav == item.key)
          ]}
        >
          {item.label}
        </.link>
      </div>
    </header>
    """
  end

  def theme_toggle(assigns) do
    ~H"""
    <div class="relative flex flex-row items-center rounded-full border border-slate-200 bg-slate-100 p-0.5 dark:border-slate-700 dark:bg-slate-800">
      <div class="absolute left-0.5 top-0.5 size-7 rounded-full bg-white shadow-sm transition-all dark:bg-slate-700 [[data-theme=light]_&]:left-[30px] [[data-theme=dark]_&]:left-[58px] [[data-theme-source=system]_&]:!left-0.5" />
      <button
        :for={
          {theme, label, icon_name} <- [
            {"system", "Tema del sistema", "hero-computer-desktop-micro"},
            {"light", "Tema claro", "hero-sun-micro"},
            {"dark", "Tema oscuro", "hero-moon-micro"}
          ]
        }
        type="button"
        aria-label={label}
        class="relative z-10 flex size-7 cursor-pointer items-center justify-center rounded-full text-slate-600 hover:text-slate-900 dark:text-slate-300 dark:hover:text-white"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme={theme}
      >
        <.icon name={icon_name} class="size-4" />
      </button>
    </div>
    """
  end

  defp nav_links do
    [
      %{
        key: :dashboard,
        dom_id: "nav-dashboard-link",
        to: ~p"/",
        icon: "hero-squares-2x2",
        label: "Panel"
      },
      %{
        key: :enfermedades,
        dom_id: "nav-enfermedades-link",
        to: ~p"/enfermedades",
        icon: "hero-clipboard-document-list",
        label: "Enfermedades"
      },
      %{
        key: :users,
        dom_id: "nav-users-link",
        to: ~p"/users",
        icon: "hero-users",
        label: "Usuarios"
      }
    ]
  end

  defp nav_item_classes(true),
    do: "bg-teal-50 text-teal-700 dark:bg-teal-950/60 dark:text-teal-300"

  defp nav_item_classes(false),
    do:
      "text-slate-600 hover:bg-slate-100 hover:text-slate-900 dark:text-slate-300 dark:hover:bg-slate-800 dark:hover:text-white"

  defp authenticated_user(%{current_user: %{id: _} = user}), do: user
  defp authenticated_user(_), do: nil
end
