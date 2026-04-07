defmodule QuizApp.Notifications.Notification do
  use Ecto.Schema
  import Ecto.Changeset

  schema "notifications" do
    field :type, :string, default: "email"
    field :status, :string, default: "pending"
    field :sent_at, :utc_datetime

    belongs_to :attempt, QuizApp.Attempts.Attempt

    timestamps(type: :utc_datetime)
  end

  def changeset(notification, attrs) do
    notification
    |> cast(attrs, [:type, :status, :sent_at, :attempt_id])
    |> validate_required([:attempt_id])
    |> validate_inclusion(:type, ["email", "sms", "push"])
    |> validate_inclusion(:status, ["pending", "sent", "failed"])
    |> foreign_key_constraint(:attempt_id)
  end
end
