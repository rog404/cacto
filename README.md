# 🌵 Cacto

**A minimalist Elixir library for PostgreSQL with Brazilian naming conventions**

Cacto is a simplified ORM built from scratch in Elixir, using nature metaphors to create an intuitive development experience with Brazilian terminology.

## 🌿 Philosophy

Cacto brings Brazilian naming to the ORM world, using familiar nature terms:
- **Espinho** (Schema) - Defines your data structure
- **Adubo** (Connection Pool) - Manages PostgreSQL connections efficiently
- **Raiz** (Repository) - Searches and manipulates database data

## 🚀 Installation

Add `cacto` to your dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:cacto, "~> 0.1.0"},
    {:postgrex, "~> 0.21"}
  ]
end
```

## 📋 Prerequisites

- Elixir ~> 1.18
- PostgreSQL 13+
- Docker (required for testing)

## 🌱 Basic Usage

### Defining an Espinho (Schema)

```elixir
defmodule MyApp.User do
  use Cacto.Espinho

  espinho "users" do
    campo :id, :integer
    campo :name, :string
    campo :email, :string
    campo :created_at, :datetime
  end
end
```

### Configuring Adubo (Connection Pool)

```elixir
# Start the pool
{:ok, _pid} = Cacto.Adubo.preparar_solo(:main_pool, [
  username: "postgres",
  password: "postgres",
  hostname: "localhost", 
  database: "cacto_dev",
  pool_size: 10
])
```

### Using Raiz (Repository)

```elixir
defmodule MyApp.UserRepo do
  use Cacto.Raiz, adubo: :main_pool
end

# Find user by ID
user = MyApp.UserRepo.get_by(id: 1)

# Find user by email
user = MyApp.UserRepo.get_by(email: "user@example.com")

# Find user by multiple criteria
user = MyApp.UserRepo.get_by(name: "João", active: true)
```

> **Note:** The schema module is automatically inferred from the repository name. `UserRepo` → `User`

### Executing Custom Queries

```elixir
# Use pool directly
result = Cacto.Adubo.fertilizar(:main_pool, fn conn ->
  Postgrex.query!(conn, "SELECT count(*) FROM users", [])
end)
```

## 🧪 Testing

**Tests require Docker** - The project uses an isolated PostgreSQL container for testing:

```bash
# Start test database
docker compose -f docker-compose.test.yml up -d

# Run tests
mix test

# Stop test database  
docker compose -f docker-compose.test.yml down
```

The test database runs on port 5433 to avoid conflicts with local PostgreSQL instances.

## 🏗️ Architecture

### Core Modules

#### `Cacto.Espinho` - Schema DSL
- Defines data structures using macros
- Validates supported field types
- Generates metadata for mapping

#### `Cacto.Adubo` - Connection Pool 
- Robust PostgreSQL connection pool
- Client process monitoring
- Automatic recovery of bad connections
- Configurable timeout

#### `Cacto.Raiz` - Repository Pattern
- SQL query abstraction
- Automatic WHERE clause construction
- Result mapping to structs

### Supported Types

- `:string` - Text
- `:integer` - Integer numbers  
- `:float` - Decimal numbers
- `:date` - Dates
- `:datetime` - Date and time
- `:boolean` - Booleans

## 🔧 Features

### Connection Pool
- ✅ Automatic connection management
- ✅ Failed connection recovery
- ✅ Process monitoring
- ✅ Configurable timeout
- ✅ Structured logging

### Schema Definition
- ✅ Intuitive Brazilian DSL
- ✅ Type validation
- ✅ Automatic metadata
- ✅ Native struct support

### Repository Pattern  
- ✅ Type-safe queries
- ✅ Automatic mapping
- ✅ Dynamic WHERE construction
- ⏳ Insert/Update/Delete (coming in v0.2)

## 📊 Complete Example

```elixir
# 1. Define schema
defmodule Blog.Post do
  use Cacto.Espinho

  espinho "posts" do
    campo :id, :integer
    campo :title, :string
    campo :content, :string
    campo :published, :boolean
    campo :created_at, :datetime
  end
end

# 2. Configure pool
{:ok, _} = Cacto.Adubo.preparar_solo(:blog_pool, [
  username: "postgres",
  password: "postgres",
  database: "blog_db",
  pool_size: 15
])

# 3. Create repository
defmodule Blog.PostRepo do
  use Cacto.Raiz, adubo: :blog_pool
end

# 4. Use it  
post = Blog.PostRepo.get_by(id: 42)
published_post = Blog.PostRepo.get_by(published: true)
```

## 📖 Order of Operations

When using Cacto, follow this sequence of operations:

1. **Define Schema (Espinho)** - Create your data structure with field types
2. **Configure Connection Pool (Adubo)** - Start the PostgreSQL connection pool
3. **Create Repository (Raiz)** - Define your repository module linked to the pool
4. **Execute Queries** - Use repository functions to interact with the database

```
┌─────────────────────────────────────────────────────────────┐
│  1. Espinho (Schema)                                        │
│     └── Defines: table name, fields, types                  │
│                                                             │
│  2. Adubo (Connection Pool)                                 │
│     └── Manages: PostgreSQL connections                     │
│                                                             │
│  3. Raiz (Repository)                                       │
│     └── Links: Espinho + Adubo                              │
│     └── Provides: get_by/1, (future: insert/1, update/2)    │
│                                                             │
│  4. Application                                             │
│     └── Uses: Repository functions for database operations  │
└─────────────────────────────────────────────────────────────┘
```

### Naming Convention

The repository automatically infers the schema module from its name:

| Repository Module | Inferred Schema |
|-------------------|-----------------|
| `Blog.PostRepo`   | `Blog.Post`     |
| `MyApp.UserRepo`  | `MyApp.User`    |
| `Store.ProductRepo` | `Store.Product` |

## 🌟 Roadmap - Release 0.2

### Changeset Module (`Cacto.Mutação`)

A validation module for data transformations:

```elixir
# Future API
defmodule MyApp.User do
  use Cacto.Espinho

  espinho "users" do
    campo :name, :string
    campo :email, :string
    campo :age, :integer
  end
end

# Cast and validate data
changeset = Cacto.Mutação.cast(%MyApp.User{}, params, [:name, :email, :age])
changeset = Cacto.Mutação.validate_required(changeset, [:name, :email])
```

**Planned Features:**
- `cast/3` - Cast external data to schema fields with type validation
- `validate_required/2` - Ensure required fields are present
- `validate_format/3` - Validate field format with regex
- `validate_length/3` - Validate string length constraints

### Repository Write Operations

Extending `Cacto.Raiz` with write capabilities:

```elixir
# Future API
defmodule MyApp.UserRepo do
  use Cacto.Raiz, adubo: :main_pool
end

# Insert new record
{:ok, user} = MyApp.UserRepo.insert(changeset)

# Update existing record
{:ok, user} = MyApp.UserRepo.update(user, changeset)

# Delete record
{:ok, _} = MyApp.UserRepo.delete(user)
```

**Planned Features:**
- `insert/1` - Insert new records from changesets
- `update/2` - Update existing records
- `delete/1` - Delete records from database
- `all/0` - Fetch all records from table

## 📜 License

MIT License - See [LICENSE](LICENSE) for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit issues and pull requests.