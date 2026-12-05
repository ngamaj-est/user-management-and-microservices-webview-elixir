defmodule EnfermedadesAppWeb.Users.DetailComponents do
  @moduledoc """
  User detail inspection panel component for `UsersLive`.
  """

  use EnfermedadesAppWeb, :html

  attr :user, :map, required: true

  def user_detail_panel(assigns) do
    ~H"""
    <div
      id="user-detail-panel"
      class="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm dark:border-slate-800 dark:bg-slate-900"
    >
      <div class="mb-4 flex items-center justify-between">
        <div>
          <h2 class="text-lg font-bold text-slate-900 dark:text-white">
            Detalle de usuario #{@user.id}
          </h2>
          <p class="text-xs text-slate-500 dark:text-slate-400">{@user.email}</p>
        </div>
        <.link
          id="close-user-detail-link"
          patch={~p"/users"}
          class="rounded-lg p-1.5 text-slate-400 hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-slate-800"
        >
          <.icon name="hero-x-mark" class="size-5" />
        </.link>
      </div>

      <dl class="grid gap-4 sm:grid-cols-3 text-sm">
        <div class="rounded-xl bg-slate-50 p-3 dark:bg-slate-800/60">
          <dt class="text-xs font-medium text-slate-500 dark:text-slate-400">Nombre</dt>
          <dd class="mt-1 font-semibold text-slate-900 dark:text-white">{@user.name}</dd>
        </div>
        <div class="rounded-xl bg-slate-50 p-3 dark:bg-slate-800/60">
          <dt class="text-xs font-medium text-slate-500 dark:text-slate-400">Rol</dt>
          <dd class="mt-1 font-semibold text-slate-900 dark:text-white">
            {@user.role_label || Atom.to_string(@user.role)}
          </dd>
        </div>
        <div class="rounded-xl bg-slate-50 p-3 dark:bg-slate-800/60">
          <dt class="text-xs font-medium text-slate-500 dark:text-slate-400">Estado</dt>
          <dd class="mt-1 font-semibold text-slate-900 dark:text-white">
            {@user.status_label || Atom.to_string(@user.status)}
          </dd>
        </div>
      </dl>
    </div>
    """
  end
end
