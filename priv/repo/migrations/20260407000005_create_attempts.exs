defmodule QuizApp.Repo.Migrations.CreateAttempts do
  use Ecto.Migration

  def change do
    create table(:attempts) do
      add :score, :integer
      add :total, :integer
      add :percentage, :float
      add :feedback, :string
      add :completed_at, :utc_datetime
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :quiz_id, references(:quizzes, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:attempts, [:user_id])
    create index(:attempts, [:quiz_id])
  end
end
