defmodule QuizAppWeb.Router do
  use QuizAppWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/api", QuizAppWeb do
    pipe_through :api

    resources "/quizzes", QuizController, only: [:index, :show, :create]

    post "/attempts", AttemptController, :create
    get "/attempts/:id", AttemptController, :show
    post "/attempts/:id/submit", AttemptController, :submit

    get "/users/:user_id/attempts", UserController, :attempts
    get "/users/:user_id/stats", UserController, :stats
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:quiz_app, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      live_dashboard "/dashboard", metrics: QuizAppWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
