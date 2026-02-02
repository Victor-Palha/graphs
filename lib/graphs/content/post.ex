defmodule Graphs.Content.Post do
  use Ecto.Schema
  import Ecto.Changeset

  @type t() :: %__MODULE__{
          id: String.t() | nil,
          title: String.t() | nil,
          body: String.t() | nil,
          user: Graphs.Accounts.User.t() | Ecto.Association.NotLoaded.t(),
          comments: [Graphs.Content.Comment.t()] | Ecto.Association.NotLoaded.t(),
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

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
