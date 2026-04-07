defmodule QuizApp.AttemptsTest do
  use QuizApp.DataCase

  alias QuizApp.Attempts
  alias QuizApp.Notifications.Notification

  import QuizApp.QuizHelpers

  setup do
    user = create_user()
    quiz = create_quiz_with_questions(5)

    on_exit(fn ->
      # Give async notification tasks time to finish before sandbox cleanup
      Process.sleep(50)
    end)

    %{user: user, quiz: quiz}
  end

  describe "submit_attempt/2 scoring" do
    test "scores 4/5 correctly with 80% percentage", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 4)

      {:ok, result} = Attempts.submit_attempt(attempt.id, answers)

      assert result.score == 4
      assert result.total == 5
      assert result.percentage == 80.0
      assert result.completed_at != nil
    end

    test "scores 5/5 correctly with 100% percentage", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 5)

      {:ok, result} = Attempts.submit_attempt(attempt.id, answers)

      assert result.score == 5
      assert result.total == 5
      assert result.percentage == 100.0
    end

    test "scores 0/5 correctly with 0% percentage", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 0)

      {:ok, result} = Attempts.submit_attempt(attempt.id, answers)

      assert result.score == 0
      assert result.total == 5
      assert result.percentage == 0.0
    end

    test "persists answer records in the database", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 3)

      {:ok, _result} = Attempts.submit_attempt(attempt.id, answers)

      saved_answers = Repo.all(QuizApp.Attempts.Answer)
      assert length(saved_answers) == 5
      assert Enum.count(saved_answers, & &1.is_correct) == 3
    end

    test "rejects double submission", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 5)

      {:ok, _} = Attempts.submit_attempt(attempt.id, answers)
      assert {:error, :already_submitted} = Attempts.submit_attempt(attempt.id, answers)
    end
  end

  describe "submit_attempt/2 feedback tiers" do
    test "returns encouraging feedback for 80%+ (4/5)", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 4)

      {:ok, result} = Attempts.submit_attempt(attempt.id, answers)

      assert result.feedback =~ "Excellent work!"
    end

    test "returns encouraging feedback for 100% (5/5)", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 5)

      {:ok, result} = Attempts.submit_attempt(attempt.id, answers)

      assert result.feedback =~ "Excellent work!"
    end

    test "returns motivational feedback for 60-79% (3/5)", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 3)

      {:ok, result} = Attempts.submit_attempt(attempt.id, answers)

      assert result.feedback =~ "Good effort!"
    end

    test "returns improvement feedback for <60% (2/5)", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 2)

      {:ok, result} = Attempts.submit_attempt(attempt.id, answers)

      assert result.feedback =~ "Keep learning!"
    end

    test "returns improvement feedback for 0% (0/5)", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 0)

      {:ok, result} = Attempts.submit_attempt(attempt.id, answers)

      assert result.feedback =~ "Keep learning!"
    end
  end

  describe "async notification on submit" do
    test "creates a notification record that reaches sent status", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 4)

      {:ok, _result} = Attempts.submit_attempt(attempt.id, answers)

      # Poll for async task completion
      assert_notification_sent(attempt.id)
    end

    test "notification includes correct attempt_id and type", %{user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 5)

      {:ok, _result} = Attempts.submit_attempt(attempt.id, answers)

      assert_notification_sent(attempt.id)

      notification = Repo.get_by!(Notification, attempt_id: attempt.id)
      assert notification.type == "email"
      assert notification.sent_at != nil
    end
  end

  defp assert_notification_sent(attempt_id, retries \\ 20) do
    case Repo.get_by(Notification, attempt_id: attempt_id) do
      %Notification{status: "sent"} ->
        :ok

      _ when retries > 0 ->
        Process.sleep(50)
        assert_notification_sent(attempt_id, retries - 1)

      other ->
        flunk("Expected notification with status 'sent', got: #{inspect(other)}")
    end
  end
end
