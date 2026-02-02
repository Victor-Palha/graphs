defmodule Graphs.Accounts.Accounts do
  def data do
    Dataloader.Ecto.new(Graphs.Repo)
  end
end
