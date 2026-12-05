defmodule EnfermedadesAppWeb.Enfermedades.TableComponents do
  @moduledoc """
  Enfermedades stream table, row actions, and pagination footer components.
  """

  use EnfermedadesAppWeb, :html

  attr :streams_enfermedades, :any, required: true
  attr :enfermedades_empty?, :boolean, required: true
  attr :admin?, :boolean, required: true
  attr :page, :integer, required: true
  attr :total_pages, :integer, required: true
  attr :total_count, :integer, required: true

  def enfermedades_table(assigns) do
    ~H"""
    <div class="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm dark:border-slate-800 dark:bg-slate-900">
      <%= if @enfermedades_empty? do %>
        <div id="enfermedades-empty-state" class="px-6 py-12 text-center">
          <.icon name="hero-clipboard-document-list" class="mx-auto size-10 text-slate-400" />
          <h3 class="mt-3 text-sm font-semibold text-slate-900 dark:text-white">
            No se encontraron enfermedades
          </h3>
          <p class="mt-1 text-xs text-slate-500 dark:text-slate-400">
            Ajusta los filtros de búsqueda o registra una nueva enfermedad.
          </p>
        </div>
      <% else %>
        <div class="overflow-x-auto">
          <table
            id="enfermedades-table"
            class="min-w-full divide-y divide-slate-200 dark:divide-slate-800"
          >
            <thead class="bg-slate-50 dark:bg-slate-800/60">
              <tr>
                <th
                  :for={label <- ["ID", "Enfermedad", "Gravedad", "Indicadores"]}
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
              id="enfermedades-table-body"
              phx-update="stream"
              class="divide-y divide-slate-200 dark:divide-slate-800"
            >
              <tr
                :for={{dom_id, item} <- @streams_enfermedades}
                id={dom_id}
                class="transition-colors hover:bg-slate-50/80 dark:hover:bg-slate-800/40"
              >
                <td class="whitespace-nowrap px-4 py-3 text-xs font-mono text-slate-500 dark:text-slate-400">
                  #{item.id}
                </td>
                <td class="px-4 py-3">
                  <div class="text-sm font-semibold text-slate-900 dark:text-white">
                    {item.nombre}
                  </div>
                  <div class="text-xs italic text-slate-500 dark:text-slate-400">
                    {item.nombre_cientifico}
                  </div>
                </td>
                <td class="whitespace-nowrap px-4 py-3">
                  <span class={[
                    "inline-flex rounded-full px-2.5 py-0.5 text-xs font-semibold",
                    severity_badge(item.nivel_gravedad)
                  ]}>
                    {item.nivel_gravedad_label || Atom.to_string(item.nivel_gravedad)}
                  </span>
                </td>
                <td class="px-4 py-3">
                  <div class="flex flex-wrap gap-1">
                    <.flag_badge :if={item.es_contagiosa} label="Contagiosa" tone={:amber} />
                    <.flag_badge :if={item.es_cubierta_por_pos} label="POS" tone={:teal} />
                    <.flag_badge :if={item.requiere_incapacidad} label="Incapacidad" tone={:sky} />
                  </div>
                </td>
                <td class="whitespace-nowrap px-4 py-3 text-right">
                  <.row_actions item={item} admin?={@admin?} />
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
        id={"show-enfermedad-#{@item.id}"}
        patch={~p"/enfermedades/#{@item.id}"}
        class="rounded-lg border border-slate-200 px-2.5 py-1 text-xs font-medium text-slate-700 hover:bg-slate-100 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
      >
        Ver
      </.link>
      <.link
        :if={@admin?}
        id={"edit-enfermedad-#{@item.id}"}
        patch={~p"/enfermedades/#{@item.id}/edit"}
        class="rounded-lg border border-slate-200 px-2.5 py-1 text-xs font-medium text-slate-700 hover:bg-slate-100 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
      >
        Editar
      </.link>
      <button
        :if={@admin?}
        id={"delete-enfermedad-#{@item.id}"}
        type="button"
        phx-click="delete"
        phx-value-id={@item.id}
        data-confirm="¿Eliminar permanentemente esta enfermedad?"
        class="cursor-pointer rounded-lg border border-rose-200 bg-rose-50 px-2.5 py-1 text-xs font-medium text-rose-700 hover:bg-rose-100 dark:border-rose-900/60 dark:bg-rose-950/50 dark:text-rose-300"
      >
        Eliminar
      </button>
    </div>
    """
  end

  defp pagination_footer(assigns) do
    ~H"""
    <div
      id="enfermedades-pagination"
      class="flex items-center justify-between border-t border-slate-200 bg-slate-50/70 px-4 py-3 text-xs text-slate-600 dark:border-slate-800 dark:bg-slate-800/40 dark:text-slate-400"
    >
      <span id="enfermedades-pagination-info">
        Página {@page} de {max(@total_pages, 1)} ({@total_count} registros)
      </span>
      <div class="flex items-center gap-2">
        <button
          id="enfermedades-prev-page"
          type="button"
          phx-click="paginate"
          phx-value-page={max(@page - 1, 1)}
          disabled={@page <= 1}
          class="cursor-pointer rounded-lg border border-slate-200 bg-white px-3 py-1 font-medium text-slate-700 hover:bg-slate-100 disabled:cursor-not-allowed disabled:opacity-40 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200"
        >
          Anterior
        </button>
        <button
          id="enfermedades-next-page"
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

  defp flag_badge(assigns) do
    ~H"""
    <span class={["rounded-md px-2 py-0.5 text-[11px] font-medium", tone_classes(@tone)]}>
      {@label}
    </span>
    """
  end

  defp tone_classes(:amber),
    do: "bg-amber-50 text-amber-700 dark:bg-amber-950/60 dark:text-amber-300"

  defp tone_classes(:teal),
    do: "bg-teal-50 text-teal-700 dark:bg-teal-950/60 dark:text-teal-300"

  defp tone_classes(:sky), do: "bg-sky-50 text-sky-700 dark:bg-sky-950/60 dark:text-sky-300"

  defp severity_badge(:critica),
    do: "bg-rose-50 text-rose-700 dark:bg-rose-950/60 dark:text-rose-300"

  defp severity_badge(:grave),
    do: "bg-orange-50 text-orange-700 dark:bg-orange-950/60 dark:text-orange-300"

  defp severity_badge(:moderada),
    do: "bg-amber-50 text-amber-700 dark:bg-amber-950/60 dark:text-amber-300"

  defp severity_badge(_),
    do: "bg-emerald-50 text-emerald-700 dark:bg-emerald-950/60 dark:text-emerald-300"
end
