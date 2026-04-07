defmodule QuizApp.Quizzes.Option do
  use Ecto.Schema
  import Ecto.Changeset

  schema "options" do
    field :body, :string
    field :is_correct, :boolean, default: false

    belongs_to :question, QuizApp.Quizzes.Question

    timestamps(type: :utc_datetime)
  end

  def changeset(option, attrs) do
    option
    |> cast(attrs, [:body, :is_correct, :question_id])
    |> validate_required([:body, :question_id])
    |> foreign_key_constraint(:question_id)
  end

  def create_changeset(option, attrs) do
    option
    |> cast(attrs, [:body, :is_correct])
    |> validate_required([:body])
  end
end
