defmodule QuizAppWeb.QuizControllerTest do
  use QuizAppWeb.ConnCase

  import QuizApp.QuizHelpers

  setup do
    quiz = create_quiz_with_questions(3)
    %{quiz: quiz}
  end

  describe "GET /api/quizzes/:id" do
    test "excludes is_correct from options", %{conn: conn, quiz: quiz} do
      conn = get(conn, "/api/quizzes/#{quiz.id}")
      response = json_response(conn, 200)

      for question <- response["data"]["questions"],
          option <- question["options"] do
        assert Map.has_key?(option, "id")
        assert Map.has_key?(option, "body")
        refute Map.has_key?(option, "is_correct"),
               "Option #{option["id"]} should not expose is_correct"
      end
    end

    test "includes questions sorted by position", %{conn: conn, quiz: quiz} do
      conn = get(conn, "/api/quizzes/#{quiz.id}")
      response = json_response(conn, 200)

      positions = Enum.map(response["data"]["questions"], & &1["position"])
      assert positions == [1, 2, 3]
    end
  end

  describe "GET /api/quizzes" do
    test "returns only id, title, description", %{conn: conn, quiz: quiz} do
      conn = get(conn, "/api/quizzes")
      response = json_response(conn, 200)

      item = Enum.find(response["data"], &(&1["id"] == quiz.id))
      assert Map.keys(item) |> Enum.sort() == ["description", "id", "title"]
    end
  end

  describe "POST /api/quizzes" do
    test "returns 422 when quiz key is missing", %{conn: conn} do
      conn = post(conn, "/api/quizzes", %{"title" => "oops"})
      assert json_response(conn, 422)["errors"]["detail"] =~ "quiz"
    end

    test "returns 422 when title is blank", %{conn: conn} do
      conn = post(conn, "/api/quizzes", %{"quiz" => %{"description" => "no title"}})
      assert json_response(conn, 422)["errors"]["title"] != nil
    end
  end
end
