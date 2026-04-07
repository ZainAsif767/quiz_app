defmodule QuizApp.Workers.NotificationWorker do
  require Logger

  alias QuizApp.Repo
  alias QuizApp.Notifications

  @max_retries 3
  @retry_base_delay_ms 1_000

  def perform_async(attempt) do
    Task.Supervisor.start_child(QuizApp.TaskSupervisor, fn ->
      perform(attempt)
    end)
  end

  def perform(attempt) do
    attempt = Repo.preload(attempt, [:user, :quiz])

    case Notifications.create_notification(attempt.id) do
      {:ok, notification} ->
        email = Notifications.build_email(attempt)
        deliver_with_retry(notification, email, 0)

      {:error, reason} ->
        Logger.error("Failed to create notification for attempt #{attempt.id}: #{inspect(reason)}")
    end
  rescue
    e ->
      Logger.error("Notification worker crashed for attempt #{attempt.id}: #{Exception.message(e)}")
  end

  defp deliver_with_retry(notification, _email, @max_retries) do
    Logger.error("Notification #{notification.id}: failed after #{@max_retries} retries, marking as failed")
    Notifications.mark_failed(notification)
  end

  defp deliver_with_retry(notification, email, retry_count) do
    case QuizApp.Mailer.deliver(email) do
      {:ok, _} ->
        Logger.info("Notification #{notification.id}: email sent successfully")
        Notifications.mark_sent(notification)

      {:error, reason} ->
        Logger.warning(
          "Notification #{notification.id}: delivery attempt #{retry_count + 1}/#{@max_retries} failed: #{inspect(reason)}, retrying..."
        )

        Process.sleep(@retry_base_delay_ms * (retry_count + 1))
        deliver_with_retry(notification, email, retry_count + 1)
    end
  end
end
