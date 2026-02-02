defmodule GraphsWeb.Graphql.Types.User do
  use Absinthe.Schema.Notation

  @desc "Um usuário do sistema"
  object :user do
    field :id, non_null(:id)
    field :name, non_null(:string)
    field :email, non_null(:string)
    field :updated_at, non_null(:naive_datetime)
    field :inserted_at, non_null(:naive_datetime)

    # Este campo usa Dataloader para evitar N+1.
    # Sem ele, cada usuário faria uma query separada para buscar seus posts.
    @desc "Posts criados pelo usuário"
    field :posts, list_of(:post) do
      resolve(Absinthe.Resolution.Helpers.dataloader(Graphs.Content.Content))
    end
  end
end
