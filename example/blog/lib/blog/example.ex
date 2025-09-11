defmodule Blog.Example do
  @moduledoc """
  Example demonstrating Cacto v0.2 features including Broto (Changeset) and insert operations.
  """

  alias Blog.{User, UserRepo, Post, PostRepo}

  def run do
    # Start the connection pool
    setup_pool()

    # Demonstrate user operations
    IO.puts("\n🌱 === Creating Users with Broto (Changeset) === 🌱")
    create_users()

    # Demonstrate post operations  
    IO.puts("\n📝 === Creating Posts === 📝")
    create_posts()

    # Find and display data
    IO.puts("\n🔍 === Querying Data === 🔍")
    query_data()
  end

  defp setup_pool do
    IO.puts("🌿 Setting up Adubo (Connection Pool)...")
    
    {:ok, _pid} = Cacto.Adubo.preparar_solo(:users_pool, [
      username: "postgres",
      password: "postgres",
      hostname: "localhost",
      database: "blog_dev",
      pool_size: 5
    ])
    
    IO.puts("✅ Connection pool ready!")
  end

  defp create_users do
    # Valid user creation
    valid_params = %{
      "name" => "Maria Silva",
      "email" => "maria@example.com",
      "active" => "true"
    }

    IO.puts("Creating user: #{valid_params["name"]}")
    
    case UserRepo.insert(valid_params) do
      {:ok, user} ->
        IO.puts("✅ User created successfully!")
        IO.puts("   ID: #{user.id}")
        IO.puts("   Name: #{user.name}")
        IO.puts("   Email: #{user.email}")
        IO.puts("   Active: #{user.active}")

      {:error, broto} ->
        IO.puts("❌ Failed to create user")
        IO.inspect(Cacto.Broto.errors(broto))
    end

    # Invalid user creation (missing required field)
    IO.puts("\nAttempting to create user without email...")
    
    invalid_params = %{
      "name" => "João Santos",
      "active" => "false"
    }

    case UserRepo.insert(invalid_params) do
      {:ok, user} ->
        IO.puts("✅ User created: #{user.name}")

      {:error, broto} ->
        IO.puts("❌ Validation failed as expected!")
        errors = Cacto.Broto.errors(broto)
        Enum.each(errors, fn {field, message} ->
          IO.puts("   #{field}: #{message}")
        end)
    end
  end

  defp create_posts do
    # Create a valid post
    post_params = %{
      "title" => "Getting Started with Cacto",
      "content" => "Cacto is a Brazilian-themed ORM for Elixir...",
      "published" => true
    }

    IO.puts("Creating post: #{post_params["title"]}")
    
    case PostRepo.insert(post_params) do
      {:ok, post} ->
        IO.puts("✅ Post created successfully!")
        IO.puts("   ID: #{post.id}")
        IO.puts("   Title: #{post.title}")
        IO.puts("   Published: #{post.published}")

      {:error, broto} ->
        IO.puts("❌ Failed to create post")
        IO.inspect(Cacto.Broto.errors(broto))
    end

    # Create draft post
    draft_params = %{
      "title" => "Draft: Advanced Cacto Features",
      "content" => "This post is still being written...",
      "published" => "false"
    }

    IO.puts("Creating draft post: #{draft_params["title"]}")
    
    case PostRepo.insert(draft_params) do
      {:ok, post} ->
        IO.puts("✅ Draft post created!")
        IO.puts("   ID: #{post.id}")
        IO.puts("   Published: #{post.published}")

      {:error, broto} ->
        IO.puts("❌ Failed to create draft")
        IO.inspect(Cacto.Broto.errors(broto))
    end
  end

  defp query_data do
    # Find users
    IO.puts("Finding active users...")
    case UserRepo.get_by(active: true) do
      nil -> IO.puts("No active users found")
      user -> 
        IO.puts("✅ Found active user: #{user.name} (#{user.email})")
    end

    # Find posts
    IO.puts("Finding published posts...")
    case PostRepo.get_by(published: true) do
      nil -> IO.puts("No published posts found")
      post -> 
        IO.puts("✅ Found published post: #{post.title}")
    end

    IO.puts("Finding draft posts...")
    case PostRepo.get_by(published: false) do
      nil -> IO.puts("No draft posts found")
      post -> 
        IO.puts("✅ Found draft post: #{post.title}")
    end
  end
end