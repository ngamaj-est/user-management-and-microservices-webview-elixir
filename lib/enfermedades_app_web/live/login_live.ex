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
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <section
        id="login-page"
        class="mx-auto flex min-h-[calc(100vh-11rem)] max-w-md flex-col justify-center"
      >
        <div class="overflow-hidden rounded-2xl border border-slate-200 bg-white p-8 shadow-sm dark:border-slate-800 dark:bg-slate-900">
          <div class="mb-6 text-center">
            <div class="mx-auto mb-3 flex size-12 items-center justify-center rounded-2xl bg-teal-600/10 text-teal-600 dark:bg-teal-400/15 dark:text-teal-400">
              <.icon name="hero-lock-closed" class="size-6" />
            </div>
            <h1 class="text-2xl font-bold tracking-tight text-slate-900 dark:text-white">
              Iniciar sesión
            </h1>
            <p class="mt-1.5 text-sm text-slate-600 dark:text-slate-400">
              Accede al panel clínico de Usuarios y Enfermedades
            </p>
          </div>

          <%= if @error_message do %>
            <div
              id="login-error"
              role="alert"
              class="mb-5 flex items-start gap-2.5 rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-800 dark:border-rose-900/60 dark:bg-rose-950/50 dark:text-rose-200"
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
              class="mt-2 inline-flex w-full cursor-pointer items-center justify-center gap-2 rounded-xl bg-teal-600 px-4 py-2.5 text-sm font-semibold text-white shadow-sm transition-all hover:bg-teal-500 focus:outline-none focus:ring-2 focus:ring-teal-500 focus:ring-offset-2 disabled:opacity-60"
            >
              <.icon name="hero-arrow-right-end-on-rectangle" class="size-4" /> Entrar al panel
            </button>
          </.form>

          <div class="mt-6 border-t border-slate-100 pt-4 text-center text-xs text-slate-500 dark:border-slate-800 dark:text-slate-400">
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
