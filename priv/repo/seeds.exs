alias Graphs.Repo
alias Graphs.Accounts.User
alias Graphs.Content.Post
alias Graphs.Content.Comment

IO.puts("🧹 Limpando dados anteriores...")
# O delete_all funciona independentemente do tipo de ID
Repo.delete_all(Comment)
Repo.delete_all(Post)
Repo.delete_all(User)

IO.puts("👤 Criando usuários...")

users =
  1..10
  |> Enum.map(fn i ->
    {:ok, user} =
      User.changeset(%User{}, %{
        name: "Usuário #{i}",
        email: "usuario#{i}@exemplo.com"
      })
      |> Repo.insert()

    user
  end)

IO.puts("📝 Criando posts...")

posts =
  1..10
  |> Enum.map(fn i ->
    user = Enum.random(users)

    {:ok, post} =
      Post.changeset(%Post{}, %{
        title:
          "Post ##{i} - #{Enum.random(["Elixir", "Phoenix", "GraphQL", "Dataloader", "Ecto"])}",
        body:
          "Este é o corpo do post ##{i}. Escrito pelo #{user.name}. Conteúdo sobre desenvolvimento em Elixir.",
        # O user.id aqui agora será um UUID string/binary
        user_id: user.id
      })
      |> Repo.insert()

    post
  end)

IO.puts("💬 Criando comentários...")

1..20
|> Enum.each(fn i ->
  post = Enum.random(posts)
  user = Enum.random(users)

  Comment.changeset(%Comment{}, %{
    body: "Comentário ##{i} no post '#{post.title}' pelo #{user.name}.",
    post_id: post.id,
    user_id: user.id
  })
  |> Repo.insert!()
end)

IO.puts("✅ Seeds concluídos!")
IO.puts("   - #{length(users)} usuários")
IO.puts("   - #{length(posts)} posts")
IO.puts("   - 20 comentários")
