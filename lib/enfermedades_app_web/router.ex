defmodule EnfermedadesAppWeb.Router do
  use EnfermedadesAppWeb, :router

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.Controllers.EnfermedadController
  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.Controllers.UserController
  alias EnfermedadesApp.Infrastructure.Security.AuthPipeline
  alias EnfermedadesApp.Infrastructure.Security.Plugs.{EnsureActiveUserPlug, RequireRolePlug}

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {EnfermedadesAppWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
    plug OpenApiSpex.Plug.PutApiSpec, module: EnfermedadesAppWeb.ApiSpec
  end

  pipeline :api_authenticated do
    plug AuthPipeline
    plug EnsureActiveUserPlug
  end

  pipeline :api_admin do
    plug RequireRolePlug, roles: [:admin]
  end

  scope "/", EnfermedadesAppWeb do
    pipe_through :browser

    post "/session", SessionController, :create
    delete "/session", SessionController, :delete

    live_session :public_auth,
      on_mount: [{EnfermedadesAppWeb.Live.AuthHook, :redirect_if_authenticated}] do
      live "/login", LoginLive, :index
    end

    live_session :authenticated,
      on_mount: [{EnfermedadesAppWeb.Live.AuthHook, :require_authenticated_user}] do
      live "/", DashboardLive, :index
      live "/enfermedades", EnfermedadesLive, :index
      live "/enfermedades/new", EnfermedadesLive, :new
      live "/enfermedades/:id", EnfermedadesLive, :show
      live "/enfermedades/:id/edit", EnfermedadesLive, :edit
    end

    live_session :admin_only,
      on_mount: [{EnfermedadesAppWeb.Live.AuthHook, :require_admin_user}] do
      live "/users", UsersLive, :index
      live "/users/new", UsersLive, :new
      live "/users/:id", UsersLive, :show
      live "/users/:id/edit", UsersLive, :edit
      live "/users/:id/password", UsersLive, :password
    end
  end

  scope "/" do
    pipe_through :browser

    get "/swaggerui", OpenApiSpex.Plug.SwaggerUI, path: "/api/openapi"
  end

  # Public API endpoints
  scope "/api" do
    pipe_through :api

    get "/openapi", OpenApiSpex.Plug.RenderSpec, :show
    post "/users/login", UserController, :login
    post "/users", UserController, :create
  end

  # Authenticated User & Enfermedades read API endpoints
  scope "/api" do
    pipe_through [:api, :api_authenticated]

    get "/users", UserController, :index
    get "/users/:id", UserController, :show
    put "/users/:id", UserController, :update
    patch "/users/:id", UserController, :update
    patch "/users/:id/password", UserController, :change_password

    get "/enfermedades", EnfermedadController, :index
    get "/enfermedades/nombre/:nombre", EnfermedadController, :show_by_nombre
    get "/enfermedades/:id", EnfermedadController, :show
  end

  # Admin-only User & Enfermedades write/management endpoints
  scope "/api" do
    pipe_through [:api, :api_authenticated, :api_admin]

    delete "/users/:id", UserController, :delete
    patch "/users/:id/activate", UserController, :activate
    patch "/users/:id/deactivate", UserController, :deactivate

    post "/enfermedades", EnfermedadController, :create
    put "/enfermedades/:id", EnfermedadController, :update
    patch "/enfermedades/:id", EnfermedadController, :update
    delete "/enfermedades/:id", EnfermedadController, :delete
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:enfermedades_app, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: EnfermedadesAppWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
