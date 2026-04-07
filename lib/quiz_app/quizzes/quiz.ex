defmodule QuizApp.Quizzes.Quiz do
  use Ecto.Schema
  import Ecto.Changeset

  schema "quizzes" do
    field :title, :string
    field :description, :string

    has_many :questions, QuizApp.Quizzes.Question
    has_many :attempts, QuizApp.Attempts.Attempt

    timestamps(type: :utc_datetime)
  end

  def changeset(quiz, attrs) do
    quiz
    |> cast(attrs, [:title, :description])
    |> validate_required([:title])
  end
end
