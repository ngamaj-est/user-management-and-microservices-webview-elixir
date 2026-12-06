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
    admin? = admin_user?(assigns.current_scope)

    assigns =
      assigns
      |> assign(:user, user)
      |> assign(:nav_links, nav_links(admin?))

    ~H"""
    <header
      id="main-nav"
      class="sticky top-0 z-40 border-b border-[#235789]/20 bg-[#fdfffc]/95 backdrop-blur-md dark:border-[#549F93]/30 dark:bg-[#3D0B37]/95"
    >
      <div class="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
        <div class="flex items-center gap-6">
          <.link
            id="nav-brand-link"
            navigate={~p"/"}
            class="group flex items-center gap-2.5 text-[#3D0B37] dark:text-[#fdfffc]"
          >
            <span class="flex size-9 items-center justify-center rounded-xl bg-[#235789] text-[#fdfffc] shadow-sm transition-transform group-hover:scale-105 dark:bg-[#549F93]">
              <.icon name="hero-heart" class="size-5" />
            </span>
            <div class="flex flex-col leading-none">
              <span class="text-sm font-bold tracking-tight">EnfermedadesApp</span>
              <span class="text-[11px] font-medium text-[#63264A] dark:text-[#549F93]">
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
          <.theme_toggle />

          <%= if @user do %>
            <div
              id="nav-user-badge"
              class="hidden sm:flex items-center gap-2 rounded-xl border border-[#235789]/20 bg-[#549F93]/10 px-3 py-1.5 dark:border-[#549F93]/30 dark:bg-[#63264A]/45"
            >
              <span class="flex size-6 items-center justify-center rounded-full bg-[#235789] text-xs font-bold text-[#fdfffc] dark:bg-[#549F93]">
                {String.first(@user.name || "U") |> String.upcase()}
              </span>
              <div class="flex flex-col leading-tight">
                <span class="text-xs font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
                  {@user.name}
                </span>
                <span class="text-[10px] font-medium uppercase tracking-wider text-[#235789] dark:text-[#549F93]">
                  {@user.role_label || Atom.to_string(@user.role)}
                </span>
              </div>
            </div>

            <.link
              id="logout-button"
              href={~p"/session"}
              method="delete"
              class="inline-flex items-center gap-1.5 rounded-lg bg-[#3D0B37] px-3 py-2 text-xs font-semibold text-[#fdfffc] shadow-sm transition-all hover:bg-[#63264A] dark:bg-[#63264A] dark:text-[#fdfffc] dark:hover:bg-[#235789]"
            >
              <.icon name="hero-arrow-right-on-rectangle" class="size-4" /> Salir
            </.link>
          <% else %>
            <.link
              id="nav-login-link"
              navigate={~p"/login"}
              class="inline-flex items-center gap-1.5 rounded-lg bg-[#235789] px-3.5 py-2 text-xs font-semibold text-[#fdfffc] shadow-sm transition-all hover:bg-[#549F93]"
            >
              <.icon name="hero-arrow-left-on-rectangle" class="size-4" /> Iniciar sesión
            </.link>
          <% end %>
        </div>
      </div>

      <div
        :if={@user}
        class="flex md:hidden items-center gap-1 border-t border-[#235789]/15 px-4 py-2 dark:border-[#549F93]/25"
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
    <div class="relative flex flex-row items-center rounded-full border border-[#235789]/25 bg-[#549F93]/10 p-0.5 dark:border-[#549F93]/35 dark:bg-[#63264A]/60">
      <div class="absolute left-0.5 top-0.5 size-7 rounded-full bg-[#fdfffc] shadow-sm transition-all dark:bg-[#235789] [[data-theme=light]_&]:left-[30px] [[data-theme=dark]_&]:left-[58px] [[data-theme-source=system]_&]:!left-0.5" />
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
        class="relative z-10 flex size-7 cursor-pointer items-center justify-center rounded-full text-[#3D0B37]/80 hover:text-[#235789] dark:text-[#fdfffc]/85 dark:hover:text-[#fdfffc]"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme={theme}
      >
        <.icon name={icon_name} class="size-4" />
      </button>
    </div>
    """
  end

  defp nav_links(admin?) do
    base = [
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
      }
    ]

    if admin? do
      base ++
        [
          %{
            key: :users,
            dom_id: "nav-users-link",
            to: ~p"/users",
            icon: "hero-users",
            label: "Usuarios"
          }
        ]
    else
      base
    end
  end

  defp admin_user?(%{admin?: true}), do: true
  defp admin_user?(_), do: false

  defp nav_item_classes(true),
    do: "bg-[#549F93]/15 text-[#235789] dark:bg-[#549F93]/25 dark:text-[#fdfffc]"

  defp nav_item_classes(false),
    do:
      "text-[#3D0B37]/80 hover:bg-[#549F93]/10 hover:text-[#235789] dark:text-[#fdfffc]/80 dark:hover:bg-[#63264A]/60 dark:hover:text-[#fdfffc]"

  defp authenticated_user(%{current_user: %{id: _} = user}), do: user
  defp authenticated_user(_), do: nil
end
