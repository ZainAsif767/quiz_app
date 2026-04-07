defmodule QuizApp.Quizzes do
  @moduledoc """
  Context for managing quizzes, questions, and options.
  """

  import Ecto.Query
  alias QuizApp.Repo
  alias QuizApp.Quizzes.{Quiz, Question}

  def list_quizzes do
    Repo.all(Quiz)
  end

  def get_quiz(id) do
    Quiz
    |> Repo.get(id)
    |> Repo.preload(questions: {from(q in Question, order_by: q.position), :options})
    |> case do
      nil -> {:error, :not_found}
      quiz -> {:ok, quiz}
    end
  end

  def get_quiz!(id) do
    Quiz
    |> Repo.get!(id)
    |> Repo.preload(questions: {from(q in Question, order_by: q.position), :options})
  end

  def create_quiz(attrs) do
    %Quiz{}
    |> Quiz.create_changeset(attrs)
    |> Repo.insert()
  end
end
