defmodule QuizAppWeb.FallbackController do
  use QuizAppWeb, :controller

  def call(conn, {:error, :bad_request, message}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: QuizAppWeb.ErrorJSON)
    |> render(:"422", %{message: message})
  end

  def call(conn, {:error, %Ecto.Changeset{} = changeset}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: QuizAppWeb.ChangesetJSON)
    |> render(:error, changeset: changeset)
  end

  def call(conn, {:error, :not_found}) do
    conn
    |> put_status(:not_found)
    |> put_view(json: QuizAppWeb.ErrorJSON)
    |> render(:"404")
  end

  def call(conn, {:error, :already_submitted}) do
    conn
    |> put_status(:conflict)
    |> put_view(json: QuizAppWeb.ErrorJSON)
    |> render(:"409")
  end
end
