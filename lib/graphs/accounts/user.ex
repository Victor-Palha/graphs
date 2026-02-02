defmodule Graphs.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  @type t() :: %__MODULE__{
          id: String.t() | nil,
          name: String.t() | nil,
          email: String.t() | nil,
          posts: [Graphs.Content.Post.t()] | Ecto.Association.NotLoaded.t(),
          comments: [Graphs.Content.Comment.t()] | Ecto.Association.NotLoaded.t(),
          inserted_at: NaiveDateTime.t() | nil,
          updated_at: NaiveDateTime.t() | nil
        }

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :name, :string
    field :email, :string

    has_many :posts, Graphs.Content.Post, foreign_key: :user_id
    has_many :comments, Graphs.Content.Comment, foreign_key: :user_id
    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:name, :email])
    |> validate_required([:name, :email])
    |> validate_format(:email, ~r/^[^\s@]+@[^\s@]+\.[^\s@]+$/)
    |> unique_constraint(:email)
  end
end
