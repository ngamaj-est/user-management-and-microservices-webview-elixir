defmodule EnfermedadesAppWeb.Users.TableComponents do
  @moduledoc """
  Users stream table, row actions, and pagination footer components for `UsersLive`.
  """

  use EnfermedadesAppWeb, :html

  attr :streams_users, :any, required: true
  attr :users_empty?, :boolean, required: true
  attr :admin?, :boolean, required: true
  attr :page, :integer, required: true
  attr :total_pages, :integer, required: true
  attr :total_count, :integer, required: true

  def users_table(assigns) do
    ~H"""
    <div class="overflow-hidden rounded-2xl border border-[#235789]/20 bg-[#fdfffc] shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35">
      <%= if @users_empty? do %>
        <div id="users-empty-state" class="px-6 py-12 text-center">
          <.icon name="hero-users" class="mx-auto size-10 text-[#549F93]" />
          <h3 class="mt-3 text-sm font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
            No se encontraron usuarios
          </h3>
          <p class="mt-1 text-xs text-[#63264A] dark:text-[#fdfffc]/75">
            Ajusta los filtros de búsqueda o crea un nuevo usuario.
          </p>
        </div>
      <% else %>
        <div class="overflow-x-auto">
          <table
            id="users-table"
            class="min-w-full divide-y divide-[#235789]/15 dark:divide-[#549F93]/25"
          >
            <thead class="bg-[#549F93]/10 dark:bg-[#3D0B37]/70">
              <tr>
                <th
                  :for={label <- ["ID", "Usuario", "Rol", "Estado"]}
                  class="px-4 py-3 text-left text-xs font-semibold uppercase tracking-wider text-[#235789] dark:text-[#549F93]"
                >
                  {label}
                </th>
                <th class="px-4 py-3 text-right text-xs font-semibold uppercase tracking-wider text-[#235789] dark:text-[#549F93]">
                  Acciones
                </th>
              </tr>
            </thead>
            <tbody
              id="users-table-body"
              phx-update="stream"
              class="divide-y divide-[#235789]/10 dark:divide-[#549F93]/20"
            >
              <tr
                :for={{dom_id, user} <- @streams_users}
                id={dom_id}
                class="transition-colors hover:bg-[#549F93]/8 dark:hover:bg-[#63264A]/50"
              >
                <td class="whitespace-nowrap px-4 py-3 text-xs font-mono text-[#63264A] dark:text-[#549F93]">
                  #{user.id}
                </td>
                <td class="px-4 py-3">
                  <div class="text-sm font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
                    {user.name}
                  </div>
                  <div class="text-xs text-[#63264A] dark:text-[#fdfffc]/75">{user.email}</div>
                </td>
                <td class="whitespace-nowrap px-4 py-3">
                  <span class={[
                    "inline-flex rounded-full px-2.5 py-0.5 text-xs font-semibold",
                    role_badge(user.role)
                  ]}>
                    {user.role_label || Atom.to_string(user.role)}
                  </span>
                </td>
                <td class="whitespace-nowrap px-4 py-3">
                  <span class={[
                    "inline-flex rounded-full px-2.5 py-0.5 text-xs font-semibold",
                    if(user.status == :active,
                      do: "bg-[#549F93]/20 text-[#235789] dark:bg-[#549F93]/30 dark:text-[#fdfffc]",
                      else:
                        "bg-[#63264A]/15 text-[#63264A] dark:bg-[#3D0B37]/80 dark:text-[#fdfffc]/75"
                    )
                  ]}>
                    {user.status_label || Atom.to_string(user.status)}
                  </span>
                </td>
                <td class="whitespace-nowrap px-4 py-3 text-right">
                  <.row_actions user={user} admin?={@admin?} />
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      <% end %>
      <.pagination_footer page={@page} total_pages={@total_pages} total_count={@total_count} />
    </div>
    """
  end

  defp row_actions(assigns) do
    ~H"""
    <div class="inline-flex items-center justify-end gap-1.5">
      <.link
        id={"show-user-#{@user.id}"}
        patch={~p"/users/#{@user.id}"}
        class="rounded-lg border border-[#235789]/25 px-2.5 py-1 text-xs font-medium text-[#235789] hover:bg-[#549F93]/10 dark:border-[#549F93]/35 dark:text-[#fdfffc] dark:hover:bg-[#549F93]/25"
      >
        Ver
      </.link>
      <%= if @admin? do %>
        <.link
          id={"edit-user-#{@user.id}"}
          patch={~p"/users/#{@user.id}/edit"}
          class="rounded-lg border border-[#235789]/25 px-2.5 py-1 text-xs font-medium text-[#235789] hover:bg-[#549F93]/10 dark:border-[#549F93]/35 dark:text-[#fdfffc] dark:hover:bg-[#549F93]/25"
        >
          Editar
        </.link>
        <.link
          id={"password-user-#{@user.id}"}
          patch={~p"/users/#{@user.id}/password"}
          class="rounded-lg border border-[#235789]/25 px-2.5 py-1 text-xs font-medium text-[#235789] hover:bg-[#549F93]/10 dark:border-[#549F93]/35 dark:text-[#fdfffc] dark:hover:bg-[#549F93]/25"
        >
          Clave
        </.link>
        <button
          id={
            if(@user.status == :active,
              do: "deactivate-user-#{@user.id}",
              else: "activate-user-#{@user.id}"
            )
          }
          type="button"
          phx-click={if(@user.status == :active, do: "deactivate", else: "activate")}
          phx-value-id={@user.id}
          class={[
            "cursor-pointer rounded-lg border px-2.5 py-1 text-xs font-medium",
            if(@user.status == :active,
              do:
                "border-[#235789]/30 bg-[#235789]/10 text-[#235789] hover:bg-[#235789]/20 dark:border-[#235789] dark:bg-[#235789]/40 dark:text-[#fdfffc]",
              else:
                "border-[#549F93]/40 bg-[#549F93]/15 text-[#235789] hover:bg-[#549F93]/25 dark:border-[#549F93] dark:bg-[#549F93]/35 dark:text-[#fdfffc]"
            )
          ]}
        >
          {if(@user.status == :active, do: "Desactivar", else: "Activar")}
        </button>
        <button
          id={"delete-user-#{@user.id}"}
          type="button"
          phx-click="delete"
          phx-value-id={@user.id}
          data-confirm="¿Eliminar permanentemente este usuario?"
          class="cursor-pointer rounded-lg border border-[#63264A]/35 bg-[#63264A]/10 px-2.5 py-1 text-xs font-medium text-[#63264A] hover:bg-[#63264A]/20 dark:border-[#63264A] dark:bg-[#3D0B37]/80 dark:text-[#fdfffc] dark:hover:bg-[#63264A]"
        >
          Eliminar
        </button>
      <% end %>
    </div>
    """
  end

  defp pagination_footer(assigns) do
    ~H"""
    <div
      id="users-pagination"
      class="flex items-center justify-between border-t border-[#235789]/15 bg-[#549F93]/10 px-4 py-3 text-xs text-[#3D0B37] dark:border-[#549F93]/25 dark:bg-[#3D0B37]/60 dark:text-[#fdfffc]/80"
    >
      <span id="users-pagination-info">
        Página {@page} de {max(@total_pages, 1)} ({@total_count} registros)
      </span>
      <div class="flex items-center gap-2">
        <button
          id="users-prev-page"
          type="button"
          phx-click="paginate"
          phx-value-page={max(@page - 1, 1)}
          disabled={@page <= 1}
          class="cursor-pointer rounded-lg border border-[#235789]/25 bg-[#fdfffc] px-3 py-1 font-medium text-[#235789] hover:bg-[#549F93]/15 disabled:cursor-not-allowed disabled:opacity-40 dark:border-[#549F93]/35 dark:bg-[#63264A] dark:text-[#fdfffc]"
        >
          Anterior
        </button>
        <button
          id="users-next-page"
          type="button"
          phx-click="paginate"
          phx-value-page={@page + 1}
          disabled={@page >= @total_pages}
          class="cursor-pointer rounded-lg border border-[#235789]/25 bg-[#fdfffc] px-3 py-1 font-medium text-[#235789] hover:bg-[#549F93]/15 disabled:cursor-not-allowed disabled:opacity-40 dark:border-[#549F93]/35 dark:bg-[#63264A] dark:text-[#fdfffc]"
        >
          Siguiente
        </button>
      </div>
    </div>
    """
  end

  defp role_badge(:admin),
    do: "bg-[#3D0B37] text-[#fdfffc] dark:bg-[#63264A] dark:text-[#fdfffc]"

  defp role_badge(:estudiante),
    do: "bg-[#235789]/15 text-[#235789] dark:bg-[#235789]/60 dark:text-[#fdfffc]"

  defp role_badge(_),
    do: "bg-[#549F93]/15 text-[#235789] dark:bg-[#549F93]/25 dark:text-[#fdfffc]"
end
