defmodule Graphs.Content.Comment do
  use Ecto.Schema
  import Ecto.Changeset

  schema "comments" do
    field :body, :string

    belongs_to :post, Graphs.Content.Post
    belongs_to :user, Graphs.Accounts.User

    timestamps()
  end

  def changeset(comment, attrs) do
    comment
    |> cast(attrs, [:body, :post_id, :user_id])
    |> validate_required([:body, :post_id, :user_id])
    |> validate_length(:body, max: 180)
    |> assoc_constraint(:post)
    |> assoc_constraint(:user)
  end
end
