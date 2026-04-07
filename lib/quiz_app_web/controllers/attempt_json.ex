defmodule QuizAppWeb.AttemptJSON do
  alias QuizApp.Attempts.{Attempt, Answer}
  alias QuizApp.Quizzes.{Question, Option}

  def created(%{attempt: attempt}) do
    %{
      data: %{
        id: attempt.id,
        quiz: quiz_with_questions(attempt.quiz)
      }
    }
  end

  def submitted(%{attempt: attempt}) do
    %{
      data: %{
        id: attempt.id,
        score: attempt.score,
        total: attempt.total,
        percentage: attempt.percentage,
        feedback: attempt.feedback,
        completed_at: attempt.completed_at
      }
    }
  end

  def show(%{attempt: attempt}) do
    %{data: attempt_detail(attempt)}
  end

  def index(%{attempts: attempts}) do
    %{data: Enum.map(attempts, &attempt_summary/1)}
  end

  def stats(%{stats: stats}) do
    %{data: stats}
  end

  defp attempt_detail(%Attempt{} = attempt) do
    base = %{
      id: attempt.id,
      score: attempt.score,
      total: attempt.total,
      percentage: attempt.percentage,
      feedback: attempt.feedback,
      completed_at: attempt.completed_at,
      quiz: %{id: attempt.quiz.id, title: attempt.quiz.title}
    }

    if attempt.answers != [] do
      Map.put(base, :answers, Enum.map(attempt.answers, &answer_detail/1))
    else
      base
    end
  end

  defp attempt_summary(%Attempt{} = attempt) do
    %{
      id: attempt.id,
      quiz: %{id: attempt.quiz.id, title: attempt.quiz.title},
      score: attempt.score,
      total: attempt.total,
      percentage: attempt.percentage,
      completed_at: attempt.completed_at
    }
  end

  defp answer_detail(%Answer{} = answer) do
    %{
      question: question_data(answer.question),
      selected_option: option_data(answer.selected_option),
      is_correct: answer.is_correct,
      explanation: answer.question.explanation
    }
  end

  defp question_data(%Question{} = question) do
    %{
      id: question.id,
      body: question.body,
      options: Enum.map(question.options, &option_with_correct/1)
    }
  end

  defp option_data(nil), do: nil

  defp option_data(%Option{} = option) do
    %{id: option.id, body: option.body}
  end

  defp option_with_correct(%Option{} = option) do
    %{id: option.id, body: option.body, is_correct: option.is_correct}
  end

  defp quiz_with_questions(quiz) do
    %{
      id: quiz.id,
      title: quiz.title,
      description: quiz.description,
      questions:
        Enum.map(quiz.questions, fn question ->
          %{
            id: question.id,
            body: question.body,
            position: question.position,
            options:
              Enum.map(question.options, fn option ->
                %{id: option.id, body: option.body}
              end)
          }
        end)
    }
  end
end
