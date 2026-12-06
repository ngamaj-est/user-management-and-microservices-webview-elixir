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
      class="rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-6 shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35"
    >
      <div class="mb-4 flex items-center justify-between">
        <div>
          <h2 class="text-lg font-bold text-[#3D0B37] dark:text-[#fdfffc]">
            {@enfermedad.nombre} (#{@enfermedad.id})
          </h2>
          <p class="text-xs italic text-[#63264A] dark:text-[#fdfffc]/75">
            {@enfermedad.nombre_cientifico}
          </p>
        </div>
        <.link
          id="close-enfermedad-detail-link"
          patch={~p"/enfermedades"}
          class="rounded-lg p-1.5 text-[#63264A] hover:bg-[#549F93]/15 hover:text-[#235789] dark:text-[#fdfffc]/80 dark:hover:bg-[#3D0B37]"
        >
          <.icon name="hero-x-mark" class="size-5" />
        </.link>
      </div>

      <dl class="grid gap-4 sm:grid-cols-2 text-sm">
        <div class="rounded-xl bg-[#549F93]/10 p-3 dark:bg-[#3D0B37]/60">
          <dt class="text-xs font-medium text-[#235789] dark:text-[#549F93]">Gravedad</dt>
          <dd class="mt-1 font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
            {@enfermedad.nivel_gravedad_label || Atom.to_string(@enfermedad.nivel_gravedad)}
          </dd>
        </div>
        <div class="rounded-xl bg-[#549F93]/10 p-3 dark:bg-[#3D0B37]/60">
          <dt class="text-xs font-medium text-[#235789] dark:text-[#549F93]">Indicadores</dt>
          <dd class="mt-1 font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
            Contagiosa: {yes_no(@enfermedad.es_contagiosa)} · POS: {yes_no(
              @enfermedad.es_cubierta_por_pos
            )} · Incapacidad: {yes_no(@enfermedad.requiere_incapacidad)}
          </dd>
        </div>
        <div class="rounded-xl bg-[#549F93]/10 p-3 dark:bg-[#3D0B37]/60">
          <dt class="text-xs font-medium text-[#235789] dark:text-[#549F93]">Síntomas</dt>
          <dd class="mt-1 text-[#3D0B37] dark:text-[#fdfffc]">{@enfermedad.sintomas}</dd>
        </div>
        <div class="rounded-xl bg-[#549F93]/10 p-3 dark:bg-[#3D0B37]/60">
          <dt class="text-xs font-medium text-[#235789] dark:text-[#549F93]">Medicamentos</dt>
          <dd class="mt-1 text-[#3D0B37] dark:text-[#fdfffc]">{@enfermedad.medicamentos}</dd>
        </div>
      </dl>
    </div>
    """
  end

  defp yes_no(true), do: "Sí"
  defp yes_no(_), do: "No"
end
