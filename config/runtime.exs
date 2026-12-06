import Config

# 1. Cargar variables desde .env en desarrollo y test si el archivo existe
if config_env() in [:dev, :test] and File.exists?(".env") do
  ".env"
  |> File.read!()
  |> String.split("\n", trim: true)
  |> Enum.reject(&(String.starts_with?(&1, "#") or not String.contains?(&1, "=")))
  |> Enum.each(fn line ->
    [key, value] = String.split(line, "=", parts: 2)
    System.put_env(String.trim(key), String.trim(value))
  end)
end

parse_env_int = fn env_var, default ->
  case System.get_env(env_var) do
    nil ->
      default

    raw ->
      case Integer.parse(String.trim(raw)) do
        {int, ""} when int > 0 ->
          int

        _ ->
          IO.warn("Invalid #{env_var}=#{inspect(raw)}; falling back to #{default}")
          default
      end
  end
end

if System.get_env("PHX_SERVER") do
  config :enfermedades_app, EnfermedadesAppWeb.Endpoint, server: true
end

config :enfermedades_app, EnfermedadesAppWeb.Endpoint, http: [port: parse_env_int.("PORT", 4000)]

# 2. Configuración de Guardian (JWT) para todos los entornos
guardian_secret =
  System.get_env("GUARDIAN_SECRET_KEY") ||
    if config_env() == :prod do
      raise "environment variable GUARDIAN_SECRET_KEY is missing."
    else
      "clave_secreta_desarrollo_super_segura_2026_minimo_64_caracteres_largos"
    end

config :enfermedades_app, EnfermedadesApp.Infrastructure.Security.Guardian,
  issuer: "enfermedades_app",
  secret_key: guardian_secret

if config_env() == :dev do
  # Connect to the DB online or SSL remote DB, otherwise local DB
  if database_url = System.get_env("DATABASE_URL") do
    use_ssl? = not String.contains?(database_url, ["localhost", "127.0.0.1"])

    config :enfermedades_app, EnfermedadesApp.Repo,
      url: database_url,
      pool_size: String.to_integer(System.get_env("POOL_SIZE") || "10"),
      ssl: use_ssl?,
      ssl_opts: [verify: :verify_none]
  end

  # Reload browser tabs when matching files change.
  config :enfermedades_app, EnfermedadesAppWeb.Endpoint,
    live_reload: [
      web_console_logger: true,
      patterns: [
        ~r"priv/static/(?!uploads/).*\.(js|css|png|jpeg|jpg|gif|svg)$"E,
        ~r"priv/gettext/.*\.po$"E,
        ~r"lib/enfermedades_app_web/router\.ex$"E,
        ~r"lib/enfermedades_app_web/(controllers|live|components)/.*\.(ex|heex)$"E
      ]
    ]
end

if config_env() == :prod do
  database_url =
    System.get_env("DATABASE_URL") ||
      raise """
      environment variable DATABASE_URL is missing.
      For example: ecto://USER:PASS@HOST/DATABASE
      """

  maybe_ipv6 = if System.get_env("ECTO_IPV6") in ~w(true 1), do: [:inet6], else: []
  database_ssl = System.get_env("DATABASE_SSL", "true") in ~w(true 1)

  config :enfermedades_app, EnfermedadesApp.Repo,
    ssl: database_ssl,
    ssl_opts: [verify: :verify_none],
    url: database_url,
    pool_size: parse_env_int.("POOL_SIZE", 10),
    socket_options: maybe_ipv6

  secret_key_base =
    System.get_env("SECRET_KEY_BASE") ||
      raise """
      environment variable SECRET_KEY_BASE is missing.
      You can generate one by calling: mix phx.gen.secret
      """

  host =
    System.get_env("PHX_HOST") ||
      System.get_env("RENDER_EXTERNAL_HOSTNAME") ||
      "example.com"

  config :enfermedades_app, :dns_cluster_query, System.get_env("DNS_CLUSTER_QUERY")

  config :enfermedades_app, EnfermedadesAppWeb.Endpoint,
    url: [host: host, port: 443, scheme: "https"],
    http: [
      ip: {0, 0, 0, 0, 0, 0, 0, 0}
    ],
    secret_key_base: secret_key_base
end
