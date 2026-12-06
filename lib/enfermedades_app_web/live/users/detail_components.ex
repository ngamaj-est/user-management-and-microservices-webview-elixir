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
      class="rounded-2xl border border-[#235789]/20 bg-[#fdfffc] p-6 shadow-sm dark:border-[#549F93]/30 dark:bg-[#63264A]/35"
    >
      <div class="mb-4 flex items-center justify-between">
        <div>
          <h2 class="text-lg font-bold text-[#3D0B37] dark:text-[#fdfffc]">
            Detalle de usuario #{@user.id}
          </h2>
          <p class="text-xs text-[#63264A] dark:text-[#fdfffc]/75">{@user.email}</p>
        </div>
        <.link
          id="close-user-detail-link"
          patch={~p"/users"}
          class="rounded-lg p-1.5 text-[#63264A] hover:bg-[#549F93]/15 hover:text-[#235789] dark:text-[#fdfffc]/80 dark:hover:bg-[#3D0B37]"
        >
          <.icon name="hero-x-mark" class="size-5" />
        </.link>
      </div>

      <dl class="grid gap-4 sm:grid-cols-3 text-sm">
        <div class="rounded-xl bg-[#549F93]/10 p-3 dark:bg-[#3D0B37]/60">
          <dt class="text-xs font-medium text-[#235789] dark:text-[#549F93]">Nombre</dt>
          <dd class="mt-1 font-semibold text-[#3D0B37] dark:text-[#fdfffc]">{@user.name}</dd>
        </div>
        <div class="rounded-xl bg-[#549F93]/10 p-3 dark:bg-[#3D0B37]/60">
          <dt class="text-xs font-medium text-[#235789] dark:text-[#549F93]">Rol</dt>
          <dd class="mt-1 font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
            {@user.role_label || Atom.to_string(@user.role)}
          </dd>
        </div>
        <div class="rounded-xl bg-[#549F93]/10 p-3 dark:bg-[#3D0B37]/60">
          <dt class="text-xs font-medium text-[#235789] dark:text-[#549F93]">Estado</dt>
          <dd class="mt-1 font-semibold text-[#3D0B37] dark:text-[#fdfffc]">
            {@user.status_label || Atom.to_string(@user.status)}
          </dd>
        </div>
      </dl>
    </div>
    """
  end
end
