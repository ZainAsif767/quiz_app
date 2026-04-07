defmodule QuizApp.QuizHelpers do
  alias QuizApp.Repo
  alias QuizApp.Accounts.User

  def create_user(attrs \\ %{}) do
    defaults = %{name: "Test User", email: "test-#{System.unique_integer([:positive])}@example.com"}

    Repo.insert!(struct(User, Map.merge(defaults, attrs)))
  end

  def create_quiz_with_questions(num_questions \\ 5) do
    {:ok, quiz} =
      QuizApp.Quizzes.create_quiz(%{
        "title" => "Test Quiz",
        "description" => "A test quiz",
        "questions" =>
          Enum.map(1..num_questions, fn i ->
            %{
              "body" => "Question #{i}?",
              "explanation" => "Explanation for Q#{i}",
              "position" => i,
              "options" => [
                %{"body" => "Correct #{i}", "is_correct" => true},
                %{"body" => "Wrong A#{i}"},
                %{"body" => "Wrong B#{i}"},
                %{"body" => "Wrong C#{i}"}
              ]
            }
          end)
      })

    Repo.preload(quiz, questions: :options)
  end

  def build_answers(questions, opts) do
    correct_count = Keyword.fetch!(opts, :correct_count)

    questions
    |> Enum.sort_by(& &1.position)
    |> Enum.with_index()
    |> Map.new(fn {question, index} ->
      option =
        if index < correct_count do
          Enum.find(question.options, & &1.is_correct)
        else
          Enum.find(question.options, &(not &1.is_correct))
        end

      {to_string(question.id), option.id}
    end)
  end
end
