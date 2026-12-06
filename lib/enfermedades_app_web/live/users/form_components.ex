defmodule EnfermedadesAppWeb.Users.FormComponents do
  @moduledoc """
  Create, edit, and password-change form panel components for `UsersLive`.
  """

  use EnfermedadesAppWeb, :html

  @role_options [Admin: "admin", User: "user", Estudiante: "estudiante"]
  @status_options [Active: "active", Inactive: "inactive"]

  attr :live_action, :atom, required: true
  attr :user_form, Phoenix.HTML.Form, required: true
  attr :form_error, :string, default: nil

  def user_form_panel(assigns) do
    assigns =
      assigns
      |> assign(:role_options, @role_options)
      |> assign(:status_options, @status_options)

    ~H"""
    <div
      id="user-form-panel"
      class="rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-6 shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35"
    >
      <.panel_header
        close_id="close-user-form-link"
        title={if(@live_action == :new, do: "Crear nuevo usuario", else: "Editar usuario")}
      />
      <.error_banner :if={@form_error} id="user-form-error" message={@form_error} />

      <.form
        for={@user_form}
        id="user-form"
        phx-change="validate_user"
        phx-submit="save_user"
        class="grid gap-4 sm:grid-cols-2"
      >
        <.input
          field={@user_form[:name]}
          id="user-form-name"
          type="text"
          label="Nombre completo"
          required
        />
        <.input
          field={@user_form[:email]}
          id="user-form-email"
          type="email"
          label="Correo electrónico"
          required
        />
        <.input
          :if={@live_action == :new}
          field={@user_form[:password]}
          id="user-form-password"
          type="password"
          label="Contraseña"
          required
        />
        <.input
          field={@user_form[:role]}
          id="user-form-role"
          type="select"
          label="Rol"
          options={@role_options}
        />
        <.input
          field={@user_form[:status]}
          id="user-form-status"
          type="select"
          label="Estado"
          options={@status_options}
        />
        <.form_actions
          submit_id="user-form-submit"
          submit_label={if(@live_action == :new, do: "Crear usuario", else: "Guardar cambios")}
        />
      </.form>
    </div>
    """
  end

  attr :user, :map, required: true
  attr :password_form, Phoenix.HTML.Form, required: true
  attr :form_error, :string, default: nil

  def password_panel(assigns) do
    ~H"""
    <div
      id="user-password-panel"
      class="rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-6 shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35"
    >
      <.panel_header
        close_id="close-password-form-link"
        title={"Cambiar contraseña · #{@user.name}"}
      />
      <.error_banner :if={@form_error} id="password-form-error" message={@form_error} />

      <.form
        for={@password_form}
        id="password-form"
        phx-change="validate_password"
        phx-submit="save_password"
        class="grid gap-4 sm:grid-cols-2"
      >
        <.input
          field={@password_form[:current_password]}
          id="password-form-current"
          type="password"
          label="Contraseña actual"
          required
        />
        <.input
          field={@password_form[:new_password]}
          id="password-form-new"
          type="password"
          label="Nueva contraseña"
          required
        />
        <.form_actions submit_id="password-form-submit" submit_label="Actualizar contraseña" />
      </.form>
    </div>
    """
  end

  defp panel_header(assigns) do
    ~H"""
    <div class="mb-4 flex items-center justify-between">
      <h2 class="text-lg font-bold text-[#3D0B37] dark:text-[#fdfffc]">{@title}</h2>
      <.link
        id={@close_id}
        patch={~p"/users"}
        class="rounded-lg p-1.5 text-[#63264A] hover:bg-[#549F93]/15 hover:text-[#235789] dark:text-[#fdfffc]/80 dark:hover:bg-[#3D0B37]"
      >
        <.icon name="hero-x-mark" class="size-5" />
      </.link>
    </div>
    """
  end

  defp form_actions(assigns) do
    ~H"""
    <div class="sm:col-span-2 flex items-center justify-end gap-3 pt-2">
      <.link
        patch={~p"/users"}
        class="rounded-xl border border-[#235789]/25 px-4 py-2 text-sm font-semibold text-[#3D0B37] hover:bg-[#549F93]/10 dark:border-[#549F93]/35 dark:text-[#fdfffc] dark:hover:bg-[#3D0B37]"
      >
        Cancelar
      </.link>
      <button
        id={@submit_id}
        type="submit"
        class="cursor-pointer rounded-xl bg-[#235789] px-4 py-2 text-sm font-semibold text-[#fdfffc] shadow-sm hover:bg-[#549F93]"
      >
        {@submit_label}
      </button>
    </div>
    """
  end

  defp error_banner(assigns) do
    ~H"""
    <div
      id={@id}
      role="alert"
      class="mb-4 rounded-xl border border-[#63264A]/35 bg-[#63264A]/10 px-4 py-3 text-sm text-[#3D0B37] dark:border-[#63264A] dark:bg-[#63264A]/60 dark:text-[#fdfffc]"
    >
      {@message}
    </div>
    """
  end
end
