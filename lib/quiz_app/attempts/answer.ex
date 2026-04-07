defmodule QuizApp.Attempts.Answer do
  use Ecto.Schema
  import Ecto.Changeset

  schema "answers" do
    field :is_correct, :boolean, default: false

    belongs_to :attempt, QuizApp.Attempts.Attempt
    belongs_to :question, QuizApp.Quizzes.Question
    belongs_to :selected_option, QuizApp.Quizzes.Option

    timestamps(type: :utc_datetime)
  end

  def changeset(answer, attrs) do
    answer
    |> cast(attrs, [:is_correct, :attempt_id, :question_id, :selected_option_id])
    |> validate_required([:attempt_id, :question_id])
    |> foreign_key_constraint(:attempt_id)
    |> foreign_key_constraint(:question_id)
    |> foreign_key_constraint(:selected_option_id)
  end
end
