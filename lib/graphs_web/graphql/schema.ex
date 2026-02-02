defmodule GraphsWeb.Graphql.Schema do
  use Absinthe.Schema
  import_types(Absinthe.Type.Custom)
  import_types(GraphsWeb.Graphql.Types.User)
  import_types(GraphsWeb.Graphql.Types.Post)
  import_types(GraphsWeb.Graphql.Types.Comment)

  def plugins do
    [Absinthe.Middleware.Dataloader | Absinthe.Plugin.defaults()]
  end

  def context(ctx) do
    loader =
      Dataloader.new()
      |> Dataloader.add_source(Graphs.Content.Content, Graphs.Content.Content.data())

    Map.put(ctx, :loader, loader)
  end

  query do
    @desc "Lista todos os usuários"
    field :users, non_null(list_of(non_null(:user))) do
      resolve(&GraphsWeb.Graphql.Resolvers.all_users/3)
    end

    @desc "Busca um usuário pelo ID"
    field :user, :user do
      arg(:id, non_null(:id))
      resolve(&GraphsWeb.Graphql.Resolvers.get_user/3)
    end

    @desc "Lista todos os posts"
    field :posts, non_null(list_of(non_null(:post))) do
      resolve(&GraphsWeb.Graphql.Resolvers.all_posts/3)
    end

    @desc "Busca um post pelo ID"
    field :post, :post do
      arg(:id, non_null(:id))
      resolve(&GraphsWeb.Graphql.Resolvers.get_post/3)
    end
  end
end
