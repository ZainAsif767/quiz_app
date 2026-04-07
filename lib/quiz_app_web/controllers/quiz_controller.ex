defmodule QuizAppWeb.QuizController do
  use QuizAppWeb, :controller

  alias QuizApp.Quizzes

  action_fallback QuizAppWeb.FallbackController

  def index(conn, _params) do
    quizzes = Quizzes.list_quizzes()
    render(conn, :index, quizzes: quizzes)
  end

  def show(conn, %{"id" => id}) do
    with {:ok, quiz} <- Quizzes.get_quiz(id) do
      render(conn, :show, quiz: quiz)
    end
  end

  def create(conn, %{"quiz" => quiz_params}) do
    with {:ok, quiz} <- Quizzes.create_quiz(quiz_params) do
      quiz = QuizApp.Repo.preload(quiz, questions: :options)

      conn
      |> put_status(:created)
      |> render(:created, quiz: quiz)
    end
  end

  def create(_conn, _params) do
    {:error, :bad_request, "Missing required parameter: quiz"}
  end
end
