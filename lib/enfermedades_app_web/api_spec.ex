defmodule EnfermedadesAppWeb.ApiSpec do
  @moduledoc """
  OpenAPI 3.0 specification for the Enfermedades & Users REST API.
  """

  @behaviour OpenApiSpex.OpenApi

  alias OpenApiSpex.{Components, Info, OpenApi, Paths, SecurityScheme, Server}
  alias EnfermedadesAppWeb.{Endpoint, Router}

  @impl OpenApiSpex.OpenApi
  def spec do
    %OpenApi{
      servers: [
        server_from_endpoint()
      ],
      info: %Info{
        title: "Enfermedades & Users API",
        version: "1.0.0",
        description: "Hexagonal Architecture & DDD REST API for User Management and Diseases."
      },
      paths: Paths.from_router(Router),
      components: %Components{
        securitySchemes: %{
          "bearerAuth" => %SecurityScheme{
            type: "http",
            scheme: "bearer",
            bearerFormat: "JWT"
          }
        }
      }
    }
    |> OpenApiSpex.resolve_schema_modules()
  end

  defp server_from_endpoint do
    if Process.whereis(Endpoint) do
      Server.from_endpoint(Endpoint)
    else
      %Server{url: "/"}
    end
  end
end
