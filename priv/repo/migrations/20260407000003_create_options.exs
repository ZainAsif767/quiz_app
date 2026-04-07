defmodule QuizApp.Repo.Migrations.CreateOptions do
  use Ecto.Migration

  def change do
    create table(:options) do
      add :body, :text, null: false
      add :is_correct, :boolean, default: false, null: false
      add :question_id, references(:questions, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:options, [:question_id])
  end
end
