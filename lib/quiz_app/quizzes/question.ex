defmodule QuizApp.Quizzes.Question do
  use Ecto.Schema
  import Ecto.Changeset

  schema "questions" do
    field :body, :string
    field :explanation, :string
    field :position, :integer

    belongs_to :quiz, QuizApp.Quizzes.Quiz
    has_many :options, QuizApp.Quizzes.Option

    timestamps(type: :utc_datetime)
  end

  def changeset(question, attrs) do
    question
    |> cast(attrs, [:body, :explanation, :position, :quiz_id])
    |> validate_required([:body, :position, :quiz_id])
    |> foreign_key_constraint(:quiz_id)
  end

  def create_changeset(question, attrs) do
    question
    |> cast(attrs, [:body, :explanation, :position])
    |> validate_required([:body, :position])
    |> cast_assoc(:options, with: &QuizApp.Quizzes.Option.create_changeset/2)
  end
end
