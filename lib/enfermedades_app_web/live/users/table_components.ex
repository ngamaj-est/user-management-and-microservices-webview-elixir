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
    <div class="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm dark:border-slate-800 dark:bg-slate-900">
      <%= if @users_empty? do %>
        <div id="users-empty-state" class="px-6 py-12 text-center">
          <.icon name="hero-users" class="mx-auto size-10 text-slate-400" />
          <h3 class="mt-3 text-sm font-semibold text-slate-900 dark:text-white">
            No se encontraron usuarios
          </h3>
          <p class="mt-1 text-xs text-slate-500 dark:text-slate-400">
            Ajusta los filtros de búsqueda o crea un nuevo usuario.
          </p>
        </div>
      <% else %>
        <div class="overflow-x-auto">
          <table id="users-table" class="min-w-full divide-y divide-slate-200 dark:divide-slate-800">
            <thead class="bg-slate-50 dark:bg-slate-800/60">
              <tr>
                <th
                  :for={label <- ["ID", "Usuario", "Rol", "Estado"]}
                  class="px-4 py-3 text-left text-xs font-semibold uppercase tracking-wider text-slate-500 dark:text-slate-400"
                >
                  {label}
                </th>
                <th class="px-4 py-3 text-right text-xs font-semibold uppercase tracking-wider text-slate-500 dark:text-slate-400">
                  Acciones
                </th>
              </tr>
            </thead>
            <tbody
              id="users-table-body"
              phx-update="stream"
              class="divide-y divide-slate-200 dark:divide-slate-800"
            >
              <tr
                :for={{dom_id, user} <- @streams_users}
                id={dom_id}
                class="transition-colors hover:bg-slate-50/80 dark:hover:bg-slate-800/40"
              >
                <td class="whitespace-nowrap px-4 py-3 text-xs font-mono text-slate-500 dark:text-slate-400">
                  #{user.id}
                </td>
                <td class="px-4 py-3">
                  <div class="text-sm font-semibold text-slate-900 dark:text-white">
                    {user.name}
                  </div>
                  <div class="text-xs text-slate-500 dark:text-slate-400">{user.email}</div>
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
                      do:
                        "bg-emerald-50 text-emerald-700 dark:bg-emerald-950/60 dark:text-emerald-300",
                      else: "bg-slate-100 text-slate-600 dark:bg-slate-800 dark:text-slate-400"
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
        class="rounded-lg border border-slate-200 px-2.5 py-1 text-xs font-medium text-slate-700 hover:bg-slate-100 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
      >
        Ver
      </.link>
      <.link
        id={"edit-user-#{@user.id}"}
        patch={~p"/users/#{@user.id}/edit"}
        class="rounded-lg border border-slate-200 px-2.5 py-1 text-xs font-medium text-slate-700 hover:bg-slate-100 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
      >
        Editar
      </.link>
      <.link
        id={"password-user-#{@user.id}"}
        patch={~p"/users/#{@user.id}/password"}
        class="rounded-lg border border-slate-200 px-2.5 py-1 text-xs font-medium text-slate-700 hover:bg-slate-100 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
      >
        Clave
      </.link>
      <%= if @admin? do %>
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
                "border-amber-200 bg-amber-50 text-amber-800 hover:bg-amber-100 dark:border-amber-900/60 dark:bg-amber-950/50 dark:text-amber-300",
              else:
                "border-emerald-200 bg-emerald-50 text-emerald-800 hover:bg-emerald-100 dark:border-emerald-900/60 dark:bg-emerald-950/50 dark:text-emerald-300"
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
          class="cursor-pointer rounded-lg border border-rose-200 bg-rose-50 px-2.5 py-1 text-xs font-medium text-rose-700 hover:bg-rose-100 dark:border-rose-900/60 dark:bg-rose-950/50 dark:text-rose-300"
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
      class="flex items-center justify-between border-t border-slate-200 bg-slate-50/70 px-4 py-3 text-xs text-slate-600 dark:border-slate-800 dark:bg-slate-800/40 dark:text-slate-400"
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
          class="cursor-pointer rounded-lg border border-slate-200 bg-white px-3 py-1 font-medium text-slate-700 hover:bg-slate-100 disabled:cursor-not-allowed disabled:opacity-40 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200"
        >
          Anterior
        </button>
        <button
          id="users-next-page"
          type="button"
          phx-click="paginate"
          phx-value-page={@page + 1}
          disabled={@page >= @total_pages}
          class="cursor-pointer rounded-lg border border-slate-200 bg-white px-3 py-1 font-medium text-slate-700 hover:bg-slate-100 disabled:cursor-not-allowed disabled:opacity-40 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200"
        >
          Siguiente
        </button>
      </div>
    </div>
    """
  end

  defp role_badge(:admin),
    do: "bg-indigo-50 text-indigo-700 dark:bg-indigo-950/60 dark:text-indigo-300"

  defp role_badge(:estudiante), do: "bg-sky-50 text-sky-700 dark:bg-sky-950/60 dark:text-sky-300"
  defp role_badge(_), do: "bg-slate-100 text-slate-700 dark:bg-slate-800 dark:text-slate-300"
end
