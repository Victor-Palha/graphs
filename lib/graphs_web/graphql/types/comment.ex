defmodule GraphsWeb.Graphql.Types.Comment do
  use Absinthe.Schema.Notation

  @desc "Um comentário em um post"
  object :comment do
    field :id, non_null(:id)
    field :body, non_null(:string)
    field :inserted_at, non_null(:naive_datetime)

    # Resolve o usuário autor do comentário via Dataloader.
    # Mesmo que 50 comentários sejam retornados, apenas
    # uma query será feita para buscar todos os autores.
    @desc "Usuário que criou o comentário"
    field :user, non_null(:user) do
      resolve(Absinthe.Resolution.Helpers.dataloader(Graphs.Content.Content))
    end
  end
end
