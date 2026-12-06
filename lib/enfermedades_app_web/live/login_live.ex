defmodule EnfermedadesAppWeb.LoginLive do
  @moduledoc """
  LiveView login page for authenticating users and initiating an HTTP session
  backed by a Guardian JWT.
  """

  use EnfermedadesAppWeb, :live_view

  alias EnfermedadesApp.Application.Users.DTOs.AuthUserResponseDTO
  alias EnfermedadesApp.Application.Users.Services.UserApplicationService

  @impl true
  def mount(_params, _session, socket) do
    form = to_form(%{"email" => "", "password" => ""}, as: :login)

    {:ok,
     assign(socket,
       page_title: "Iniciar sesión",
       form: form,
       error_message: nil,
       trigger_submit: false
     )}
  end

  @impl true
  def handle_event("validate", %{"login" => login_params}, socket) do
    {:noreply,
     assign(socket,
       form: to_form(login_params, as: :login),
       error_message: nil
     )}
  end

  @impl true
  def handle_event("submit", %{"login" => login_params}, socket) do
    case auth_port().login(login_params) do
      {:ok, %AuthUserResponseDTO{}} ->
        {:noreply,
         assign(socket,
           form: to_form(login_params, as: :login),
           error_message: nil,
           trigger_submit: true
         )}

      {:error, error} ->
        email = Map.get(login_params, "email", "")

        {:noreply,
         assign(socket,
           form: to_form(%{"email" => email, "password" => ""}, as: :login),
           error_message: format_error(error),
           trigger_submit: false
         )}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope} show_header={false}>
      <section
        id="login-page"
        class="mx-auto flex min-h-[calc(100vh-4rem)] max-w-md flex-col justify-center"
      >
        <div class="overflow-hidden rounded-2xl border border-[#235789]/25 bg-[#fdfffc] p-8 shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35">
          <div class="mb-6 text-center">
            <div class="mx-auto mb-3 flex size-12 items-center justify-center rounded-2xl bg-[#235789]/10 text-[#235789] dark:bg-[#549F93]/20 dark:text-[#549F93]">
              <.icon name="hero-lock-closed" class="size-6" />
            </div>
            <h1 class="text-2xl font-bold tracking-tight text-[#3D0B37] dark:text-[#fdfffc]">
              Iniciar sesión
            </h1>
            <p class="mt-1.5 text-sm text-[#63264A] dark:text-[#fdfffc]/75">
              Accede al panel clínico de Usuarios y Enfermedades
            </p>
          </div>

          <%= if @error_message do %>
            <div
              id="login-error"
              role="alert"
              class="mb-5 flex items-start gap-2.5 rounded-xl border border-[#63264A]/35 bg-[#63264A]/10 px-4 py-3 text-sm text-[#3D0B37] dark:border-[#63264A] dark:bg-[#63264A]/60 dark:text-[#fdfffc]"
            >
              <.icon name="hero-exclamation-triangle" class="mt-0.5 size-4 shrink-0" />
              <span>{@error_message}</span>
            </div>
          <% end %>

          <.form
            for={@form}
            id="login-form"
            action={~p"/session"}
            method="post"
            phx-change="validate"
            phx-submit="submit"
            phx-trigger-action={@trigger_submit}
            class="space-y-4"
          >
            <.input
              field={@form[:email]}
              id="login-email-input"
              type="email"
              label="Correo electrónico"
              placeholder="admin@crud.com"
              autocomplete="email"
              required
            />

            <.input
              field={@form[:password]}
              id="login-password-input"
              type="password"
              label="Contraseña"
              placeholder="••••••••"
              autocomplete="current-password"
              required
            />

            <button
              id="login-submit-btn"
              type="submit"
              phx-disable-with="Verificando..."
              class="mt-2 inline-flex w-full cursor-pointer items-center justify-center gap-2 rounded-xl bg-[#235789] px-4 py-2.5 text-sm font-semibold text-[#fdfffc] shadow-sm transition-all hover:bg-[#549F93] focus:outline-none focus:ring-2 focus:ring-[#235789] focus:ring-offset-2 disabled:opacity-60 dark:bg-[#549F93] dark:hover:bg-[#235789]"
            >
              <.icon name="hero-arrow-right-end-on-rectangle" class="size-4" /> Login
            </button>
          </.form>

          <div class="mt-6 border-t border-[#235789]/15 pt-4 text-center text-xs text-[#63264A]/85 dark:border-[#549F93]/25 dark:text-[#fdfffc]/70">
            Autenticación respaldada por Guardian JWT y roles (Admin / User / Estudiante)
          </div>
        </div>
      </section>
    </Layouts.app>
    """
  end

  defp auth_port do
    Application.get_env(:enfermedades_app, :user_auth_port, UserApplicationService)
  end

  defp format_error(error) when is_exception(error), do: Exception.message(error)
  defp format_error(_), do: "Credenciales inválidas. Verifica tu correo y contraseña."
end
