defmodule QuizAppWeb.AttemptControllerTest do
  use QuizAppWeb.ConnCase

  alias QuizApp.Attempts

  import QuizApp.QuizHelpers

  setup do
    user = create_user()
    quiz = create_quiz_with_questions(3)
    %{user: user, quiz: quiz}
  end

  describe "POST /api/attempts" do
    test "returns 422 when user_id and quiz_id are missing", %{conn: conn} do
      conn = post(conn, "/api/attempts", %{})
      assert json_response(conn, 422)["errors"]["detail"] =~ "user_id"
    end
  end

  describe "POST /api/attempts/:id/submit" do
    test "returns 422 when answers key is missing", %{conn: conn, user: user, quiz: quiz} do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      conn = post(conn, "/api/attempts/#{attempt.id}/submit", %{})
      assert json_response(conn, 422)["errors"]["detail"] =~ "answers"
    end
  end

  describe "GET /api/attempts/:id" do
    test "returns question-by-question breakdown with explanations", %{
      conn: conn,
      user: user,
      quiz: quiz
    } do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})

      questions = Enum.sort_by(quiz.questions, & &1.position)
      q1 = Enum.at(questions, 0)
      q2 = Enum.at(questions, 1)
      q3 = Enum.at(questions, 2)

      answers = %{
        to_string(q1.id) => Enum.find(q1.options, & &1.is_correct).id,
        to_string(q2.id) => Enum.find(q2.options, &(not &1.is_correct)).id,
        to_string(q3.id) => Enum.find(q3.options, & &1.is_correct).id
      }

      {:ok, _} = Attempts.submit_attempt(attempt.id, answers)

      # Wait for async notification to finish so it doesn't leak across tests
      Process.sleep(200)

      conn = get(conn, "/api/attempts/#{attempt.id}")
      data = json_response(conn, 200)["data"]

      assert data["score"] == 2
      assert data["total"] == 3
      assert_in_delta data["percentage"], 66.7, 0.1
      assert data["quiz"]["title"] == "Test Quiz"
      assert length(data["answers"]) == 3

      for answer <- data["answers"] do
        assert Map.has_key?(answer, "question")
        assert Map.has_key?(answer, "selected_option")
        assert is_boolean(answer["is_correct"])
        assert answer["explanation"] != nil
        assert answer["question"]["body"] != nil
        assert answer["question"]["options"] != nil
      end

      # Verify specific correctness
      a1 = Enum.find(data["answers"], &(&1["question"]["id"] == q1.id))
      assert a1["is_correct"] == true
      assert a1["explanation"] == "Explanation for Q1"

      a2 = Enum.find(data["answers"], &(&1["question"]["id"] == q2.id))
      assert a2["is_correct"] == false
      assert a2["explanation"] == "Explanation for Q2"
    end

    test "includes all options with is_correct in the breakdown", %{
      conn: conn,
      user: user,
      quiz: quiz
    } do
      {:ok, attempt} = Attempts.create_attempt(%{user_id: user.id, quiz_id: quiz.id})
      answers = build_answers(quiz.questions, correct_count: 3)
      {:ok, _} = Attempts.submit_attempt(attempt.id, answers)

      Process.sleep(200)

      conn = get(conn, "/api/attempts/#{attempt.id}")
      data = json_response(conn, 200)["data"]

      for answer <- data["answers"] do
        for option <- answer["question"]["options"] do
          assert Map.has_key?(option, "is_correct"),
                 "Attempt detail should reveal is_correct in the breakdown"
        end
      end
    end
  end
end
