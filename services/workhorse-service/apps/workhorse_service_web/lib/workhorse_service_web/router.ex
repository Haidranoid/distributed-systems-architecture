defmodule WorkhorseServiceWeb.Router do
  use WorkhorseServiceWeb, :router

  alias WorkhorseServiceWeb.Plugs

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :authenticated_api do
    plug :accepts, ["json"]
    plug Plugs.Authenticate
    plug Plugs.LoadScope
  end

  scope "/api/v1", WorkhorseServiceWeb do
    pipe_through :authenticated_api

    resources "/jobs", JobController, only: [:index, :show, :create]
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:workhorse_service_web, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/api/v1/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      live_dashboard "/dashboard", metrics: WorkhorseServiceWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
