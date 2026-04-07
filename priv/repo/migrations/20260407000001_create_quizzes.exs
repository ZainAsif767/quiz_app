defmodule QuizApp.Repo.Migrations.CreateQuizzes do
  use Ecto.Migration

  def change do
    create table(:quizzes) do
      add :title, :string, null: false
      add :description, :text

      timestamps(type: :utc_datetime)
    end
  end
end
