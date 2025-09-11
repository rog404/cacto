defmodule TestDB do
  def config do
    [
      adapter: :postgres,
      hostname: "localhost",
      port: 5432,
      username: "postgres",
      password: "postgres",
      database: "postgres",
      pool_size: 1
    ]
  end

  def setup_users_table(pool_name) do
    Cacto.Adubo.fertilizar(pool_name, fn conn ->
      Postgrex.query!(conn, "DROP TABLE IF EXISTS users CASCADE", [])

      Postgrex.query!(
        conn,
        """
          CREATE TABLE users (
            id SERIAL PRIMARY KEY,
            name VARCHAR(100),
            email VARCHAR(100) UNIQUE,
            age INTEGER,
            salary DECIMAL,
            active BOOLEAN,
            birth_date DATE,
            created_at TIMESTAMP
          )
        """,
        []
      )
    end)
  end

  def insert_test_users(pool_name) do
    Cacto.Adubo.fertilizar(pool_name, fn conn ->
      Postgrex.query!(
        conn,
        """
          INSERT INTO users (name, email, age, salary, active, birth_date, created_at) 
          VALUES 
            ('Alice', 'alice@test.com', 25, 5000.0, true, '1999-01-15', '2024-01-01 10:00:00'),
            ('Bob', 'bob@test.com', 30, 6000.0, false, '1994-05-20', '2024-01-02 11:00:00')
        """,
        []
      )
    end)
  end

  def setup_posts_table(pool_name) do
    Cacto.Adubo.fertilizar(pool_name, fn conn ->
      Postgrex.query!(conn, "DROP TABLE IF EXISTS posts CASCADE", [])

      Postgrex.query!(
        conn,
        """
          CREATE TABLE posts (
            id SERIAL PRIMARY KEY,
            title VARCHAR(255),
            content TEXT,
            published BOOLEAN,
            published_at TIMESTAMP
          )
        """,
        []
      )
    end)
  end

  def insert_test_posts(pool_name) do
    Cacto.Adubo.fertilizar(pool_name, fn conn ->
      Postgrex.query!(
        conn,
        """
          INSERT INTO posts (title, content, published, published_at) 
          VALUES 
            ('First Post', 'This is the first post', true, '2024-01-01 10:00:00'),
            ('Draft Post', 'This is a draft', false, NULL)
        """,
        []
      )
    end)
  end

  def unique_pool_name do
    :"test_pool_#{:rand.uniform(100_000)}"
  end
end
