# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :enfermedades_app,
  ecto_repos: [EnfermedadesApp.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configure the endpoint
config :enfermedades_app, EnfermedadesAppWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: EnfermedadesAppWeb.ErrorHTML, json: EnfermedadesAppWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: EnfermedadesApp.PubSub,
  live_view: [signing_salt: "kglvA/nD"]

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :enfermedades_app, EnfermedadesApp.Mailer, adapter: Swoosh.Adapters.Local

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  enfermedades_app: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.3.3",
  enfermedades_app: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Inyección de dependencias (Puertos -> Adaptadores)
config :enfermedades_app,
  user_repository_adapter:
    EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.UserPostgresAdapter,
  user_read_query_adapter:
    EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.UserPostgresAdapter,
  enfermedad_repository_adapter:
    EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.EnfermedadPostgresAdapter,
  enfermedad_read_query_adapter:
    EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.EnfermedadPostgresAdapter,
  disease_repository_adapter:
    EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.EnfermedadPostgresAdapter,
  password_hasher_adapter: EnfermedadesApp.Infrastructure.Security.BcryptPasswordHasher,
  token_provider_adapter: EnfermedadesApp.Infrastructure.Security.GuardianTokenProvider,
  user_command_port: EnfermedadesApp.Application.Users.Services.UserApplicationService,
  user_query_port: EnfermedadesApp.Application.Users.Services.UserApplicationService,
  user_auth_port: EnfermedadesApp.Application.Users.Services.UserApplicationService,
  enfermedad_command_port:
    EnfermedadesApp.Application.Enfermedades.Services.EnfermedadApplicationService,
  enfermedad_query_port:
    EnfermedadesApp.Application.Enfermedades.Services.EnfermedadApplicationService

# Configuración de JWT con Guardian
config :enfermedades_app, EnfermedadesApp.Infrastructure.Security.Guardian,
  issuer: "enfermedades_app"

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
