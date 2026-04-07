defmodule QuizAppWeb.UserController do
  use QuizAppWeb, :controller

  alias QuizApp.{Accounts, Attempts}

  action_fallback QuizAppWeb.FallbackController

  def attempts(conn, %{"user_id" => user_id}) do
    with {:ok, _user} <- Accounts.get_user(user_id) do
      attempts = Attempts.list_user_attempts(user_id)

      conn
      |> put_view(json: QuizAppWeb.AttemptJSON)
      |> render(:index, attempts: attempts)
    end
  end

  def stats(conn, %{"user_id" => user_id}) do
    with {:ok, _user} <- Accounts.get_user(user_id) do
      stats = Attempts.user_stats(user_id)

      conn
      |> put_view(json: QuizAppWeb.AttemptJSON)
      |> render(:stats, stats: stats)
    end
  end
end
