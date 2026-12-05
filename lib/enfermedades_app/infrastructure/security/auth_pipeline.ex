defmodule EnfermedadesApp.Infrastructure.Security.AuthPipeline do
  @moduledoc """
  Guardian Plug pipeline that verifies Bearer JWT tokens, enforces
  authentication, and loads the current `User` resource.
  """

  use Guardian.Plug.Pipeline,
    otp_app: :enfermedades_app,
    module: EnfermedadesApp.Infrastructure.Security.Guardian,
    error_handler: EnfermedadesApp.Infrastructure.Security.AuthErrorHandler

  plug Guardian.Plug.VerifyHeader, scheme: "Bearer"
  plug Guardian.Plug.EnsureAuthenticated
  plug Guardian.Plug.LoadResource
end
