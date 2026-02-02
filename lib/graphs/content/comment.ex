defmodule Graphs.Content.Comment do
  use Ecto.Schema
  import Ecto.Changeset

  @type t() :: %__MODULE__{
          id: String.t() | nil,
          body: String.t() | nil,
          post: Graphs.Content.Post.t() | Ecto.Association.NotLoaded.t(),
          user: Graphs.Accounts.User.t() | Ecto.Association.NotLoaded.t(),
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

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
