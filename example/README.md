# 🌵 Cacto Example: Blog Application

This example demonstrates Cacto v0.2 features including the new **Broto** (Changeset) module and enhanced **Raiz** (Repository) with insert operations.

## 🌱 What This Example Shows

- **Espinho** (Schema) definitions for User and Post
- **Adubo** (Connection Pool) setup
- **Broto** (Changeset) for data validation and casting
- **Raiz** (Repository) for database queries and inserts
- Error handling and validation patterns

## 🚀 Running the Example

1. **Start PostgreSQL** (ensure you have a database called `blog_dev`)
2. **Navigate to the example directory:**
   ```bash
   cd example/blog
   ```

3. **Install dependencies:**
   ```bash
   mix deps.get
   ```

4. **Run the example:**
   ```bash
   iex -S mix
   ```

5. **In the IEx console:**
   ```elixir
   Blog.run()
   ```

## 📋 Example Output

The example will demonstrate:

```
🌿 Setting up Adubo (Connection Pool)...
✅ Connection pool ready!

🌱 === Creating Users with Broto (Changeset) === 🌱
Creating user: Maria Silva
✅ User created successfully!
   ID: 1
   Name: Maria Silva
   Email: maria@example.com
   Active: true

Attempting to create user without email...
❌ Validation failed as expected!
   email: is required

📝 === Creating Posts === 📝
Creating post: Getting Started with Cacto
✅ Post created successfully!
   ID: 1
   Title: Getting Started with Cacto
   Published: true

🔍 === Querying Data === 🔍
Finding active users...
✅ Found active user: Maria Silva (maria@example.com)
```

## 🌿 Code Structure

### Schemas (Espinho)
- `Blog.User` - User schema with name, email, and active fields
- `Blog.Post` - Post schema with title, content, and published fields

### Repositories (Raiz)
- `Blog.UserRepo` - User repository operations
- `Blog.PostRepo` - Post repository operations

### Example Runner
- `Blog.Example` - Demonstrates all Cacto features
- `Blog.run/0` - Entry point for the example

## 🌱 Key Patterns Demonstrated

### 1. Data Casting and Validation
```elixir
broto = User
|> Cacto.Broto.cast(params, [:name, :email, :active])
|> Cacto.Broto.validate_required([:name, :email])
```

### 2. Database Insertion
```elixir
case UserRepo.insert(broto) do
  {:ok, user} -> 
    # Handle successful creation
  {:error, changeset} -> 
    # Handle validation errors
end
```

### 3. Type-Safe Queries
```elixir
user = UserRepo.get_by(active: true)
post = PostRepo.get_by(published: false)
```

This example showcases the power and simplicity of Cacto's Brazilian-themed ORM approach! 🇧🇷