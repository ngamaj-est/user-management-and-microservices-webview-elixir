defmodule EnfermedadesAppWeb.Enfermedades.DetailComponents do
  @moduledoc """
  Enfermedad detail inspection panel component for `EnfermedadesLive`.
  """

  use EnfermedadesAppWeb, :html

  attr :enfermedad, :map, required: true

  def enfermedad_detail_panel(assigns) do
    ~H"""
    <div
      id="enfermedad-detail-panel"
      class="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm dark:border-slate-800 dark:bg-slate-900"
    >
      <div class="mb-4 flex items-center justify-between">
        <div>
          <h2 class="text-lg font-bold text-slate-900 dark:text-white">
            {@enfermedad.nombre} (#{@enfermedad.id})
          </h2>
          <p class="text-xs italic text-slate-500 dark:text-slate-400">
            {@enfermedad.nombre_cientifico}
          </p>
        </div>
        <.link
          id="close-enfermedad-detail-link"
          patch={~p"/enfermedades"}
          class="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-slate-800"
        >
          <.icon name="hero-x-mark" class="size-5" />
        </.link>
      </div>

      <dl class="grid gap-4 sm:grid-cols-2 text-sm">
        <div class="rounded-xl bg-slate-50 p-3 dark:bg-slate-800/60">
          <dt class="text-xs font-medium text-slate-500 dark:text-slate-400">Gravedad</dt>
          <dd class="mt-1 font-semibold text-slate-900 dark:text-white">
            {@enfermedad.nivel_gravedad_label || Atom.to_string(@enfermedad.nivel_gravedad)}
          </dd>
        </div>
        <div class="rounded-xl bg-slate-50 p-3 dark:bg-slate-800/60">
          <dt class="text-xs font-medium text-slate-500 dark:text-slate-400">Indicadores</dt>
          <dd class="mt-1 font-semibold text-slate-900 dark:text-white">
            Contagiosa: {yes_no(@enfermedad.es_contagiosa)} · POS: {yes_no(
              @enfermedad.es_cubierta_por_pos
            )} · Incapacidad: {yes_no(@enfermedad.requiere_incapacidad)}
          </dd>
        </div>
        <div class="rounded-xl bg-slate-50 p-3 dark:bg-slate-800/60">
          <dt class="text-xs font-medium text-slate-500 dark:text-slate-400">Síntomas</dt>
          <dd class="mt-1 text-slate-800 dark:text-slate-200">{@enfermedad.sintomas}</dd>
        </div>
        <div class="rounded-xl bg-slate-50 p-3 dark:bg-slate-800/60">
          <dt class="text-xs font-medium text-slate-500 dark:text-slate-400">Medicamentos</dt>
          <dd class="mt-1 text-slate-800 dark:text-slate-200">{@enfermedad.medicamentos}</dd>
        </div>
      </dl>
    </div>
    """
  end

  defp yes_no(true), do: "Sí"
  defp yes_no(_), do: "No"
end
