defmodule Graphs.Repo.Migrations.Users do
  use Ecto.Migration

  def change do
    execute "CREATE EXTENSION IF NOT EXISTS pgcrypto"

    create table(:users, primary_key: false) do
      add :id, :binary_id, default: fragment("gen_random_uuid()"), null: false, primary_key: true
      add :name, :string, null: false
      add :email, :string, null: false
      timestamps()
    end

    create unique_index(:users, [:email])
  end
end
