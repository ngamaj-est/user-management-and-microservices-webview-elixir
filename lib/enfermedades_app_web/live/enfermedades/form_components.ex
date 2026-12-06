defmodule EnfermedadesAppWeb.Enfermedades.FormComponents do
  @moduledoc """
  Create and edit form panel components for `EnfermedadesLive`.
  """

  use EnfermedadesAppWeb, :html

  @severity_options [Leve: "Leve", Moderada: "Moderada", Grave: "Grave", Critica: "Critica"]

  attr :live_action, :atom, required: true
  attr :enfermedad_form, Phoenix.HTML.Form, required: true
  attr :form_error, :string, default: nil

  def enfermedad_form_panel(assigns) do
    assigns = assign(assigns, :severity_options, @severity_options)

    ~H"""
    <div
      id="enfermedad-form-panel"
      class="rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-6 shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35"
    >
      <div class="mb-4 flex items-center justify-between">
        <h2 class="text-lg font-bold text-[#3D0B37] dark:text-[#fdfffc]">
          {if(@live_action == :new, do: "Registrar enfermedad", else: "Editar enfermedad")}
        </h2>
        <.link
          id="close-enfermedad-form-link"
          patch={~p"/enfermedades"}
          class="rounded-lg p-1.5 text-[#63264A] hover:bg-[#549F93]/15 hover:text-[#235789] dark:text-[#fdfffc]/80 dark:hover:bg-[#3D0B37]"
        >
          <.icon name="hero-x-mark" class="size-5" />
        </.link>
      </div>

      <div
        :if={@form_error}
        id="enfermedad-form-error"
        role="alert"
        class="mb-4 rounded-xl border border-[#63264A]/35 bg-[#63264A]/10 px-4 py-3 text-sm text-[#3D0B37] dark:border-[#63264A] dark:bg-[#63264A]/60 dark:text-[#fdfffc]"
      >
        {@form_error}
      </div>

      <.form
        for={@enfermedad_form}
        id="enfermedad-form"
        phx-change="validate_enfermedad"
        phx-submit="save_enfermedad"
        class="grid gap-4 sm:grid-cols-2"
      >
        <.input
          field={@enfermedad_form[:nombre]}
          id="enfermedad-form-nombre"
          type="text"
          label="Nombre común"
          required
        />
        <.input
          field={@enfermedad_form[:nombre_cientifico]}
          id="enfermedad-form-cientifico"
          type="text"
          label="Nombre científico"
          required
        />
        <.input
          field={@enfermedad_form[:nivel_gravedad]}
          id="enfermedad-form-gravedad"
          type="select"
          label="Nivel de gravedad"
          options={@severity_options}
        />
        <.input
          field={@enfermedad_form[:medicamentos]}
          id="enfermedad-form-medicamentos"
          type="text"
          label="Medicamentos (separados por coma)"
          required
        />

        <div class="sm:col-span-2">
          <.input
            field={@enfermedad_form[:sintomas]}
            id="enfermedad-form-sintomas"
            type="textarea"
            label="Síntomas (separados por coma)"
            rows="3"
            required
          />
        </div>

        <div class="sm:col-span-2 flex flex-wrap gap-6 pt-1">
          <.input
            field={@enfermedad_form[:es_contagiosa]}
            id="enfermedad-form-contagiosa"
            type="checkbox"
            label="Es contagiosa"
          />
          <.input
            field={@enfermedad_form[:es_cubierta_por_pos]}
            id="enfermedad-form-pos"
            type="checkbox"
            label="Cubierta por POS"
          />
          <.input
            field={@enfermedad_form[:requiere_incapacidad]}
            id="enfermedad-form-incapacidad"
            type="checkbox"
            label="Requiere incapacidad"
          />
        </div>

        <div class="sm:col-span-2 flex items-center justify-end gap-3 pt-2">
          <.link
            patch={~p"/enfermedades"}
            class="rounded-xl border border-[#235789]/25 px-4 py-2 text-sm font-semibold text-[#3D0B37] hover:bg-[#549F93]/10 dark:border-[#549F93]/35 dark:text-[#fdfffc] dark:hover:bg-[#3D0B37]"
          >
            Cancelar
          </.link>
          <button
            id="enfermedad-form-submit"
            type="submit"
            class="cursor-pointer rounded-xl bg-[#235789] px-4 py-2 text-sm font-semibold text-[#fdfffc] shadow-sm hover:bg-[#549F93]"
          >
            {if(@live_action == :new, do: "Registrar enfermedad", else: "Guardar cambios")}
          </button>
        </div>
      </.form>
    </div>
    """
  end
end
