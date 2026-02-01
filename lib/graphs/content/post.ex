defmodule Graphs.Content.Post do
  use Ecto.Schema
  import Ecto.Changeset

  schema "posts" do
    field :title, :string
    field :body, :string

    belongs_to :user, Graphs.Accounts.User
    has_many :comments, Graphs.Content.Comment, foreign_key: :post_id

    timestamps()
  end

  def changeset(post, attrs) do
    post
    |> cast(attrs, [:title, :body, :user_id])
    |> validate_required([:title, :body, :user_id])
    |> validate_length(:title, max: 100)
    |> assoc_constraint(:user)
  end
end
