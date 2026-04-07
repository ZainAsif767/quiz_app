defmodule QuizApp.Attempts.Attempt do
  use Ecto.Schema
  import Ecto.Changeset

  schema "attempts" do
    field :score, :integer
    field :total, :integer
    field :percentage, :float
    field :feedback, :string
    field :completed_at, :utc_datetime

    belongs_to :user, QuizApp.Accounts.User
    belongs_to :quiz, QuizApp.Quizzes.Quiz
    has_many :answers, QuizApp.Attempts.Answer
    has_many :notifications, QuizApp.Notifications.Notification

    timestamps(type: :utc_datetime)
  end

  def changeset(attempt, attrs) do
    attempt
    |> cast(attrs, [:score, :total, :percentage, :feedback, :completed_at, :user_id, :quiz_id])
    |> validate_required([:user_id, :quiz_id])
    |> foreign_key_constraint(:user_id)
    |> foreign_key_constraint(:quiz_id)
  end
end
