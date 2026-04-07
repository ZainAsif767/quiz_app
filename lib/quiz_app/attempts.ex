defmodule QuizApp.Attempts do
  @moduledoc """
  Context for quiz attempts, answer submission, scoring, and user statistics.
  """

  import Ecto.Query
  alias QuizApp.Repo
  alias QuizApp.Attempts.{Attempt, Answer}
  alias QuizApp.Quizzes.Question

  def create_attempt(attrs) do
    %Attempt{}
    |> Attempt.changeset(attrs)
    |> Repo.insert()
    |> case do
      {:ok, attempt} ->
        attempt =
          attempt
          |> Repo.preload(quiz: [questions: {from(q in Question, order_by: q.position), :options}])

        {:ok, attempt}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  def get_attempt(id) do
    Attempt
    |> Repo.get(id)
    |> Repo.preload([
      :quiz,
      answers: [:selected_option, question: :options]
    ])
    |> case do
      nil -> {:error, :not_found}
      attempt -> {:ok, attempt}
    end
  end

  def submit_attempt(id, answers_map) do
    with {:ok, attempt} <- get_attempt(id),
         :ok <- validate_not_completed(attempt) do
      quiz = QuizApp.Quizzes.get_quiz!(attempt.quiz_id)
      questions = quiz.questions
      total = length(questions)
      now = DateTime.utc_now() |> DateTime.truncate(:second)

      answer_records =
        Enum.map(questions, fn question ->
          selected_option_id = answers_map[to_string(question.id)]
          correct_option = Enum.find(question.options, & &1.is_correct)
          is_correct = correct_option != nil && selected_option_id == correct_option.id

          %{
            attempt_id: attempt.id,
            question_id: question.id,
            selected_option_id: selected_option_id,
            is_correct: is_correct,
            inserted_at: now,
            updated_at: now
          }
        end)

      score = Enum.count(answer_records, & &1.is_correct)
      percentage = if total > 0, do: Float.round(score / total * 100, 1), else: 0.0
      feedback = generate_feedback(percentage)

      Ecto.Multi.new()
      |> Ecto.Multi.insert_all(:answers, Answer, answer_records)
      |> Ecto.Multi.update(:attempt, Attempt.changeset(attempt, %{
        score: score,
        total: total,
        percentage: percentage,
        feedback: feedback,
        completed_at: now
      }))
      |> Repo.transaction()
      |> case do
        {:ok, %{attempt: attempt}} ->
          QuizApp.Notifications.send_email_async(attempt)
          {:ok, attempt}

        {:error, _op, changeset, _changes} ->
          {:error, changeset}
      end
    end
  end

  def list_user_attempts(user_id) do
    Attempt
    |> where([a], a.user_id == ^user_id)
    |> order_by([a], desc: a.inserted_at)
    |> Repo.all()
    |> Repo.preload(:quiz)
  end

  def user_stats(user_id) do
    query =
      from a in Attempt,
        where: a.user_id == ^user_id and not is_nil(a.completed_at),
        select: %{
          total_attempts: count(a.id),
          average_score: avg(a.score),
          average_percentage: avg(a.percentage)
        }

    case Repo.one(query) do
      %{total_attempts: 0} ->
        %{total_attempts: 0, average_score: 0.0, average_percentage: 0.0}

      stats ->
        %{
          total_attempts: stats.total_attempts,
          average_score: round_or_zero(stats.average_score),
          average_percentage: round_or_zero(stats.average_percentage)
        }
    end
  end

  defp validate_not_completed(%Attempt{completed_at: nil}), do: :ok
  defp validate_not_completed(_), do: {:error, :already_submitted}

  defp generate_feedback(percentage) when percentage >= 80,
    do: "Excellent work! You have a strong understanding of the material. Keep it up!"

  defp generate_feedback(percentage) when percentage >= 60,
    do: "Good effort! You're on the right track. Review the explanations to strengthen your knowledge."

  defp generate_feedback(_percentage),
    do: "Keep learning! Review the material and try again. Every attempt brings you closer to mastery."

  defp round_or_zero(nil), do: 0.0

  defp round_or_zero(%Decimal{} = val),
    do: val |> Decimal.to_float() |> Float.round(1)

  defp round_or_zero(val) when is_float(val), do: Float.round(val, 1)
end
