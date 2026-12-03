defmodule EnfermedadesApp.Repo do
  use Ecto.Repo,
    otp_app: :enfermedades_app,
    adapter: Ecto.Adapters.Postgres
end
