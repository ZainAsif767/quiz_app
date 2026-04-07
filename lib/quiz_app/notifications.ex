defmodule QuizApp.Notifications do
  @moduledoc """
  Context for building and tracking email notifications for quiz results.
  """

  import Swoosh.Email

  alias QuizApp.Repo
  alias QuizApp.Notifications.Notification

  def send_email_async(attempt) do
    QuizApp.Workers.NotificationWorker.perform_async(attempt)
  end

  def create_notification(attempt_id) do
    %Notification{}
    |> Notification.changeset(%{attempt_id: attempt_id, type: "email", status: "pending"})
    |> Repo.insert()
  end

  def build_email(attempt) do
    new()
    |> to({attempt.user.name, attempt.user.email})
    |> from({"QuizApp", "noreply@quizapp.com"})
    |> subject("Quiz Results: #{attempt.quiz.title}")
    |> text_body("""
    Hi #{attempt.user.name},

    Here are your results for "#{attempt.quiz.title}":

    Score: #{attempt.score}/#{attempt.total}
    Percentage: #{attempt.percentage}%
    Feedback: #{attempt.feedback}

    Completed at: #{Calendar.strftime(attempt.completed_at, "%B %d, %Y at %H:%M UTC")}

    Keep learning and improving!

    - The QuizApp Team
    """)
  end

  def mark_sent(notification) do
    now = DateTime.utc_now() |> DateTime.truncate(:second)

    notification
    |> Notification.changeset(%{status: "sent", sent_at: now})
    |> Repo.update()
  end

  def mark_failed(notification) do
    notification
    |> Notification.changeset(%{status: "failed"})
    |> Repo.update()
  end
end
