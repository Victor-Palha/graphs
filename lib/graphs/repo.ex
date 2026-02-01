defmodule Graphs.Repo do
  use Ecto.Repo,
    otp_app: :graphs,
    adapter: Ecto.Adapters.Postgres
end
