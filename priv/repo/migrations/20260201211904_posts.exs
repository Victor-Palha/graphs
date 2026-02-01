defmodule Graphs.Repo.Migrations.Posts do
  use Ecto.Migration

  def change do
    execute "CREATE EXTENSION IF NOT EXISTS pgcrypto"

    create table(:posts, primary_key: false) do
      add :id, :binary_id, default: fragment("gen_random_uuid()"), null: false, primary_key: true
      add :title, :string, null: false, size: 100
      add :body, :text

      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      timestamps()
    end

    create index(:posts, [:user_id])
  end
end
