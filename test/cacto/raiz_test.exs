defmodule Cacto.RaizTest do
  use ExUnit.Case, async: true

  alias Fixtures.User

  @test_config [
    hostname: "localhost",
    port: 5432,
    username: "postgres",
    password: "postgres",
    database: "postgres",
    pool_size: 3,
    timeout: 1000
  ]

  describe "get_by/2" do
    setup do
      pool_name = :test_pool_raiz
      start_supervised!({Cacto.Adubo, {pool_name, @test_config}}, id: pool_name)

      Cacto.Adubo.fertilizar(pool_name, fn conn ->
        Postgrex.query!(conn, "DROP TABLE IF EXISTS users CASCADE", [])

        Postgrex.query!(
          conn,
          """
          CREATE TABLE users (
            id SERIAL PRIMARY KEY,
            name VARCHAR(100),
            email VARCHAR(100),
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

      on_exit(fn ->
        Cacto.Adubo.fertilizar(pool_name, fn conn ->
          Postgrex.query!(conn, "DROP TABLE IF EXISTS users CASCADE", [])
        end)
      end)

      {:ok, pool_name: pool_name}
    end

    test "returns struct when record is found", %{pool_name: pool_name} do
      user = Cacto.Raiz.get_by(pool_name, User, name: "Alice")

      assert %User{} = user
      assert user.name == "Alice"
      assert user.email == "alice@test.com"
      assert user.age == 25
      assert user.active == true
      assert user.__meta__.state == :loaded
      assert user.__meta__.source == "users"
    end

    test "returns nil when no record is found", %{pool_name: pool_name} do
      user = Cacto.Raiz.get_by(pool_name, User, name: "NonExistent")
      assert user == nil
    end

    test "raises when multiple records are found", %{pool_name: pool_name} do
      Cacto.Adubo.fertilizar(pool_name, fn conn ->
        Postgrex.query!(
          conn,
          """
          INSERT INTO users (name, email, age, salary, active, birth_date, created_at) 
          VALUES ('Charlie', 'charlie@test.com', 25, 4000.0, true, '1999-03-10', '2024-01-03 12:00:00')
          """,
          []
        )
      end)

      assert_raise RuntimeError, ~r/Expected at most 1 result, got 2/, fn ->
        Cacto.Raiz.get_by(pool_name, User, age: 25)
      end
    end

    test "works with multiple field clauses", %{pool_name: pool_name} do
      user = Cacto.Raiz.get_by(pool_name, User, name: "Alice", age: 25)

      assert %User{} = user
      assert user.name == "Alice"
      assert user.age == 25
    end
  end
end
