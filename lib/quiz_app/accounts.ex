defmodule QuizApp.Accounts do
  @moduledoc """
  Context for user account management.
  """

  alias QuizApp.Repo
  alias QuizApp.Accounts.User

  def get_user(id) do
    case Repo.get(User, id) do
      nil -> {:error, :not_found}
      user -> {:ok, user}
    end
  end
end
