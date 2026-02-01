# MyApp — API GraphQL com Dataloader

Projeto de estudo para aprender como usar **Dataloaders** com **Absinthe** e **Phoenix** para resolver o problema N+1.

---

## Estrutura do Projeto

```
lib/
├── my_app/
│   ├── accounts/
│   │   └── user.ex              # Schema Ecto: User
│   ├── content/
│   │   ├── post.ex              # Schema Ecto: Post
│   │   └── comment.ex           # Schema Ecto: Comment
│   ├── loaders/                 # ← Os Dataloaders (núcleo do projeto)
│   │   ├── posts.ex             # Batch de posts por user_id
│   │   ├── comments.ex          # Batch de comentários por post_id
│   │   └── users.ex             # Batch de usuários por id
│   ├── graphql/
│   │   ├── schema.ex            # Schema Absinthe (context + queries + mutations)
│   │   ├── resolvers.ex         # Resolvers das queries e mutations
│   │   └── types/
│   │       ├── user.ex          # Tipo GraphQL: User
│   │       ├── post.ex          # Tipo GraphQL: Post
│   │       └── comment.ex       # Tipo GraphQL: Comment
│   ├── repo.ex                  # Ecto Repo
│   ├── router.ex                # Phoenix Router
│   └── endpoint.ex              # Phoenix Endpoint
├── config/
│   ├── config.exs
│   ├── dev.exs
│   └── test.exs
└── priv/repo/
    ├── migrations/              # Migrations do banco
    └── seeds.exs                # Dados de exemplo
```

---

## Como Rodar

```bash
# 1. Instala dependências
mix deps.get

# 2. Cria o banco, faz migrate e roda seeds
mix ecto.setup

# 3. Inicia o servidor
mix phx.server
```

O endpoint GraphQL estará disponível em: **http://localhost:4000/api/graphql**

---

## Exemplo de Queries

### Query básica — lista usuários com posts e comentários

Esta query demonstra o Dataloader em ação. Sem ele, cada usuário faria uma query
separada para buscar posts, e cada post faria outra para comentários.

```graphql
query {
  users {
    id
    name
    email
    posts {
      id
      title
      comments {
        id
        body
        user {
          name
        }
      }
    }
  }
}
```

**Com Dataloader, ao invés de N+1 queries, são feitas apenas 4:**
1. `SELECT * FROM users`
2. `SELECT * FROM posts WHERE user_id IN (1, 2, 3, 4, 5)`
3. `SELECT * FROM comments WHERE post_id IN (1, 2, ..., 10)`
4. `SELECT * FROM users WHERE id IN (1, 2, 3, 4, 5)` ← para resolver `comment.user`

---

### Query de um único post com autor e comentários

```graphql
query {
  post(id: "1") {
    title
    body
    user {
      name
      email
    }
    comments {
      body
      user {
        name
      }
    }
  }
}
```

---

### Mutation — criar usuário

```graphql
mutation {
  createUser(name: "João Silva", email: "joao@exemplo.com") {
    id
    name
    email
  }
}
```

### Mutation — criar post

```graphql
mutation {
  createPost(title: "Meu novo post", body: "Conteúdo aqui...", userId: "1") {
    id
    title
    user {
      name
    }
  }
}
```

### Mutation — criar comentário

```graphql
mutation {
  createComment(body: "Ótimo post!", postId: "1", userId: "2") {
    id
    body
    user {
      name
    }
  }
}
```

---

## Como o Dataloader Funciona Neste Projeto

Cada loader implementa o behaviour `Dataloader.Batch` com duas funções:

- **`batch_fn/2`** — recebe todos os IDs acumulados e executa UMA query no banco
- **`resolve_batch/3`** — distribui os resultados do batch para cada ID individual

### Exemplo: `MyApp.Loaders.Posts`

```elixir
# 1. batch_fn recebe todos os user_ids de uma vez
def batch_fn(query, user_ids) do
  # Executa: SELECT * FROM posts WHERE user_id IN (1, 2, 3, ...)
  query
  |> where([p], p.user_id in ^user_ids)
  |> Repo.all()
  |> Enum.group_by(&:user_id)  # Agrupa: %{1 => [...], 2 => [...]}
end

# 2. resolve_batch é chamado para cada user_id individual
def resolve_batch(_query, user_id, batch_return) do
  {:ok, Map.get(batch_return, user_id, [])}  # Retorna apenas os posts desse usuário
end
```

### Como usar nos resolvers

```elixir
# No tipo GraphQL do User, o campo `posts` usa o Dataloader:
field :posts, non_null(list_of(non_null(:post))) do
  resolve &resolve_posts/3
end

defp resolve_posts(user, _args, %{context: %{loader: loader}}) do
  loader
  |> Dataloader.load(Post, user.id)  # Acumula o ID (não executa query ainda)
  |> Dataloader.await                # Aguarda o resultado do batch
end
```

---

## Dica para Testar o N+1

Para ver claramente a diferença, ative as queries de debug no ambiente dev:

```elixir
# config/dev.exs
config :my_app, MyApp.Repo,
  show_debug_queries: true   # ← Isso já está configurado
```

Ao executar a query de todos os usuários com posts e comentários, observe no
console do servidor: serão apenas **4 queries** no banco, independente de
quantos usuários, posts ou comentários existirem.
