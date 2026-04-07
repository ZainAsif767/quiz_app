defmodule QuizApp.Repo.Migrations.CreateQuestions do
  use Ecto.Migration

  def change do
    create table(:questions) do
      add :body, :text, null: false
      add :explanation, :text
      add :position, :integer, null: false
      add :quiz_id, references(:quizzes, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:questions, [:quiz_id])
  end
end
