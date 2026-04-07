defmodule QuizAppWeb.AttemptController do
  use QuizAppWeb, :controller

  alias QuizApp.Attempts

  action_fallback QuizAppWeb.FallbackController

  def create(conn, %{"user_id" => user_id, "quiz_id" => quiz_id}) do
    with {:ok, attempt} <- Attempts.create_attempt(%{user_id: user_id, quiz_id: quiz_id}) do
      conn
      |> put_status(:created)
      |> render(:created, attempt: attempt)
    end
  end

  def create(_conn, _params) do
    {:error, :bad_request, "Missing required parameters: user_id, quiz_id"}
  end

  def show(conn, %{"id" => id}) do
    with {:ok, attempt} <- Attempts.get_attempt(id) do
      render(conn, :show, attempt: attempt)
    end
  end

  def submit(conn, %{"id" => id, "answers" => answers}) when is_map(answers) do
    answers_map =
      Map.new(answers, fn {question_id, option_id} ->
        {to_string(question_id), option_id}
      end)

    with {:ok, attempt} <- Attempts.submit_attempt(id, answers_map) do
      render(conn, :submitted, attempt: attempt)
    end
  end

  def submit(_conn, %{"id" => _id}) do
    {:error, :bad_request, "Missing required parameter: answers (must be a map of question_id to option_id)"}
  end
end
