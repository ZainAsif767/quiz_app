defmodule QuizApp.Repo.Migrations.CreateAnswers do
  use Ecto.Migration

  def change do
    create table(:answers) do
      add :is_correct, :boolean, default: false, null: false
      add :attempt_id, references(:attempts, on_delete: :delete_all), null: false
      add :question_id, references(:questions, on_delete: :delete_all), null: false
      add :selected_option_id, references(:options, on_delete: :nilify_all)

      timestamps(type: :utc_datetime)
    end

    create index(:answers, [:attempt_id])
    create index(:answers, [:question_id])
    create index(:answers, [:selected_option_id])
  end
end
