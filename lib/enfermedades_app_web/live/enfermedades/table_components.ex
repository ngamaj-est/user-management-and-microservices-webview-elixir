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
    <div class="overflow-hidden rounded-2xl border border-[#235789]/20 bg-[#fdfffc] shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35">
      <%= if @enfermedades_empty? do %>
        <div id="enfermedades-empty-state" class="px-6 py-12 text-center">
          <.icon name="hero-clipboard-document-list" class="mx-auto size-10 text-[#549F93]" />
          <h3 class="mt-3 text-sm font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
            No se encontraron enfermedades
          </h3>
          <p class="mt-1 text-xs text-[#63264A] dark:text-[#fdfffc]/75">
            Ajusta los filtros de búsqueda o registra una nueva enfermedad.
          </p>
        </div>
      <% else %>
        <div class="overflow-x-auto">
          <table
            id="enfermedades-table"
            class="min-w-full divide-y divide-[#235789]/15 dark:divide-[#549F93]/25"
          >
            <thead class="bg-[#549F93]/10 dark:bg-[#3D0B37]/70">
              <tr>
                <th
                  :for={label <- ["ID", "Enfermedad", "Gravedad", "Indicadores"]}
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
              id="enfermedades-table-body"
              phx-update="stream"
              class="divide-y divide-[#235789]/10 dark:divide-[#549F93]/20"
            >
              <tr
                :for={{dom_id, item} <- @streams_enfermedades}
                id={dom_id}
                class="transition-colors hover:bg-[#549F93]/8 dark:hover:bg-[#63264A]/50"
              >
                <td class="whitespace-nowrap px-4 py-3 text-xs font-mono text-[#63264A] dark:text-[#549F93]">
                  #{item.id}
                </td>
                <td class="px-4 py-3">
                  <div class="text-sm font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
                    {item.nombre}
                  </div>
                  <div class="text-xs italic text-[#63264A] dark:text-[#fdfffc]/75">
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
        class="rounded-lg border border-[#235789]/25 px-2.5 py-1 text-xs font-medium text-[#235789] hover:bg-[#549F93]/10 dark:border-[#549F93]/35 dark:text-[#fdfffc] dark:hover:bg-[#549F93]/25"
      >
        Ver
      </.link>
      <.link
        :if={@admin?}
        id={"edit-enfermedad-#{@item.id}"}
        patch={~p"/enfermedades/#{@item.id}/edit"}
        class="rounded-lg border border-[#235789]/25 px-2.5 py-1 text-xs font-medium text-[#235789] hover:bg-[#549F93]/10 dark:border-[#549F93]/35 dark:text-[#fdfffc] dark:hover:bg-[#549F93]/25"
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
        class="cursor-pointer rounded-lg border border-[#63264A]/35 bg-[#63264A]/10 px-2.5 py-1 text-xs font-medium text-[#63264A] hover:bg-[#63264A]/20 dark:border-[#63264A] dark:bg-[#3D0B37]/80 dark:text-[#fdfffc] dark:hover:bg-[#63264A]"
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
      class="flex items-center justify-between border-t border-[#235789]/15 bg-[#549F93]/10 px-4 py-3 text-xs text-[#3D0B37] dark:border-[#549F93]/25 dark:bg-[#3D0B37]/60 dark:text-[#fdfffc]/80"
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
          class="cursor-pointer rounded-lg border border-[#235789]/25 bg-[#fdfffc] px-3 py-1 font-medium text-[#235789] hover:bg-[#549F93]/15 disabled:cursor-not-allowed disabled:opacity-40 dark:border-[#549F93]/35 dark:bg-[#63264A] dark:text-[#fdfffc]"
        >
          Anterior
        </button>
        <button
          id="enfermedades-next-page"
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

  defp flag_badge(assigns) do
    ~H"""
    <span class={["rounded-md px-2 py-0.5 text-[11px] font-medium", tone_classes(@tone)]}>
      {@label}
    </span>
    """
  end

  defp tone_classes(:amber),
    do: "bg-[#63264A]/15 text-[#63264A] dark:bg-[#63264A] dark:text-[#fdfffc]"

  defp tone_classes(:teal),
    do: "bg-[#549F93]/20 text-[#235789] dark:bg-[#549F93]/30 dark:text-[#fdfffc]"

  defp tone_classes(:sky),
    do: "bg-[#235789]/15 text-[#235789] dark:bg-[#235789]/60 dark:text-[#fdfffc]"

  defp severity_badge(:critica),
    do: "bg-[#3D0B37] text-[#fdfffc] dark:bg-[#63264A] dark:text-[#fdfffc]"

  defp severity_badge(:grave),
    do: "bg-[#63264A]/15 text-[#63264A] dark:bg-[#63264A]/70 dark:text-[#fdfffc]"

  defp severity_badge(:moderada),
    do: "bg-[#235789]/15 text-[#235789] dark:bg-[#235789]/60 dark:text-[#fdfffc]"

  defp severity_badge(_),
    do: "bg-[#549F93]/20 text-[#235789] dark:bg-[#549F93]/30 dark:text-[#fdfffc]"
end
