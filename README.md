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

# Find user
user = MyApp.UserRepo.get_by(MyApp.User, id: 1)
user = MyApp.UserRepo.get_by(MyApp.User, email: "user@example.com")
```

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

## 🌟 Next Steps - Release 0.2 (Optional)

### Changeset Module Implementation
Implementation of the Changeset module that allows `cast/3` for a Schema with only the specified fields, validating data types. The module should also implement the `validate_required/2` function.

### Repository Insert Function
Implementation of the `insert/1` function for the Repo module, which will receive a Changeset struct and create the row in the database.