defmodule GraphsWeb.Graphql.Resolvers do
  import Ecto.Query
  alias Graphs.Repo
  alias Graphs.Accounts.User
  alias Graphs.Content.Post

  # --- Queries ---

  def all_users(_parent, _args, _info) do
    {:ok, Repo.all(User)}
  end

  def get_user(_parent, %{id: id}, _info) do
    case Repo.get(User, id) do
      nil ->
        {:error, "Usuário não encontrado"}

      user ->
        {:ok, user}
    end
  end

  def all_posts(_parent, _args, _info) do
    {:ok, Repo.all(from p in Post, order_by: [desc: p.inserted_at])}
  end

  def get_post(_parent, %{id: id}, _info) do
    case Repo.get(Post, id) do
      nil -> {:error, "Post não encontrado"}
      post -> {:ok, post}
    end
  end

  # --- Mutations ---

  def create_user(_parent, attrs, _info) do
    case User.changeset(%User{}, attrs) |> Repo.insert() do
      {:ok, user} -> {:ok, user}
      {:error, changeset} -> {:error, format_errors(changeset)}
    end
  end

  def create_post(_parent, attrs, _info) do
    case Post.changeset(%Post{}, attrs) |> Repo.insert() do
      {:ok, post} -> {:ok, post}
      {:error, changeset} -> {:error, format_errors(changeset)}
    end
  end

  def create_comment(_parent, attrs, _info) do
    case Graphs.Content.Comment.changeset(%Graphs.Content.Comment{}, attrs)
         |> Repo.insert() do
      {:ok, comment} -> {:ok, comment}
      {:error, changeset} -> {:error, format_errors(changeset)}
    end
  end

  # Helper para formatar erros do Ecto Changeset
  defp format_errors(changeset) do
    changeset.errors
    |> Enum.map(fn {field, messages} ->
      "#{field}: #{Enum.join(messages, ", ")}"
    end)
    |> Enum.join("; ")
  end
end
