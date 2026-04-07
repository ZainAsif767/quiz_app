defmodule QuizAppWeb.QuizJSON do
  alias QuizApp.Quizzes.{Quiz, Question, Option}

  def index(%{quizzes: quizzes}) do
    %{data: Enum.map(quizzes, &quiz_summary/1)}
  end

  def show(%{quiz: quiz}) do
    %{data: quiz_detail(quiz)}
  end

  def created(%{quiz: quiz}) do
    %{data: quiz_full(quiz)}
  end

  defp quiz_summary(%Quiz{} = quiz) do
    %{
      id: quiz.id,
      title: quiz.title,
      description: quiz.description
    }
  end

  defp quiz_detail(%Quiz{} = quiz) do
    %{
      id: quiz.id,
      title: quiz.title,
      description: quiz.description,
      questions: Enum.map(quiz.questions, &question_without_answers/1)
    }
  end

  defp quiz_full(%Quiz{} = quiz) do
    %{
      id: quiz.id,
      title: quiz.title,
      description: quiz.description,
      questions: Enum.map(quiz.questions, &question_with_answers/1)
    }
  end

  defp question_without_answers(%Question{} = question) do
    %{
      id: question.id,
      body: question.body,
      position: question.position,
      options: Enum.map(question.options, &option_without_correct/1)
    }
  end

  defp question_with_answers(%Question{} = question) do
    %{
      id: question.id,
      body: question.body,
      explanation: question.explanation,
      position: question.position,
      options: Enum.map(question.options, &option_full/1)
    }
  end

  defp option_without_correct(%Option{} = option) do
    %{
      id: option.id,
      body: option.body
    }
  end

  defp option_full(%Option{} = option) do
    %{
      id: option.id,
      body: option.body,
      is_correct: option.is_correct
    }
  end
end
