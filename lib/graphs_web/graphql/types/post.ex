defmodule GraphsWeb.Graphql.Types.Post do
  use Absinthe.Schema.Notation

  @desc "Um post criado por um usuário"
  object :post do
    field :id, non_null(:id)
    field :title, non_null(:string)
    field :body, non_null(:string)
    field :inserted_at, non_null(:naive_datetime)

    # Resolve o usuário autor do post via Dataloader.
    # Quando múltiplos posts são retornados, todos os user_ids
    # são acumulados e buscados em uma única query.
    @desc "Usuário que criou o post"
    field :user, non_null(:user) do
      resolve(Absinthe.Resolution.Helpers.dataloader(Graphs.Content.Content))
    end

    # Resolve comentários do post via Dataloader.
    @desc "Comentários no post"
    field :comments, non_null(list_of(non_null(:comment))) do
      resolve(Absinthe.Resolution.Helpers.dataloader(Graphs.Content.Content))
    end
  end
end
