defmodule QuizApp.Repo.Migrations.CreateNotifications do
  use Ecto.Migration

  def change do
    create table(:notifications) do
      add :type, :string, default: "email", null: false
      add :status, :string, default: "pending", null: false
      add :sent_at, :utc_datetime
      add :attempt_id, references(:attempts, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:notifications, [:attempt_id])
  end
end
