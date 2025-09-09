# Blog Example

Example project demonstrating Cacto usage with **multiple databases**.

## Setup

1. Start PostgreSQL (local or Docker):
```bash
# Using Docker
docker run --name blog-postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:17.6

# Create both databases
docker exec -it blog-postgres psql -U postgres -c "CREATE DATABASE blog_dev;"
docker exec -it blog-postgres psql -U postgres -c "CREATE DATABASE users_dev;"
```

2. Create tables and sample data:

**Blog Database** (blog_dev):
```sql
# Connect to blog_dev
docker exec -it blog-postgres psql -U postgres -d blog_dev

CREATE TABLE posts (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  content TEXT,
  published BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO posts (title, content, published) VALUES 
('First Post', 'Hello World!', true),
('Draft Post', 'Work in progress...', false),
('Another Post', 'More content here', true);
```

**Users Database** (users_dev):
```sql
# Connect to users_dev  
docker exec -it blog-postgres psql -U postgres -d users_dev

CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (name, email, active) VALUES 
('John Doe', 'john@example.com', true),
('Jane Smith', 'jane@example.com', true),
('Bob Wilson', 'bob@example.com', false);
```

3. Install dependencies and run:
```bash
mix deps.get
iex -S mix
```

## Usage

This example shows how Cacto handles **multiple database connections** seamlessly:

```elixir
# Posts from blog_dev database (blog_pool - 10 connections)
post = Blog.PostRepo.get_by(id: 1)
published_post = Blog.PostRepo.get_by(published: true)

# Users from users_dev database (users_pool - 5 connections)
user = Blog.UserRepo.get_by(id: 1)
active_user = Blog.UserRepo.get_by(active: true)

# Custom queries using different pools
blog_stats = Cacto.Adubo.fertilizar(:blog_pool, fn conn ->
  Postgrex.query!(conn, "SELECT COUNT(*) as total FROM posts WHERE published = true", [])
end)

user_stats = Cacto.Adubo.fertilizar(:users_pool, fn conn ->
  Postgrex.query!(conn, "SELECT COUNT(*) as total FROM users WHERE active = true", [])
end)
```

## Architecture

This example demonstrates:
- **2 separate databases** (blog_dev, users_dev)
- **2 connection pools** with different configurations
- **Different pool sizes** (blog: 2, users: 3)
- **Isolated schemas** and repositories
- **Cross-database operations** using multiple pools
