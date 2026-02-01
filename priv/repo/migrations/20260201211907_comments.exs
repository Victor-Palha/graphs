defmodule Graphs.Repo.Migrations.Comments do
  use Ecto.Migration

  def change do
    execute "CREATE EXTENSION IF NOT EXISTS pgcrypto"

    create table(:comments, primary_key: false) do
      add :id, :binary_id, default: fragment("gen_random_uuid()"), null: false, primary_key: true
      add :body, :string, size: 180

      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :post_id, references(:posts, type: :binary_id, on_delete: :delete_all), null: false

      timestamps()
    end

    create index(:comments, [:user_id, :post_id])
  end
end
