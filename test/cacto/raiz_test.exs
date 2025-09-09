defmodule Cacto.RaizTest do
  use ExUnit.Case, async: false

  alias Fixtures.User

  describe "macro generation" do
    test "using Cacto.Raiz generates get_by/1 function" do
      defmodule TestMacroRepo do
        use Cacto.Raiz, adubo: :test_pool
      end

      assert function_exported?(TestMacroRepo, :get_by, 1)
      refute function_exported?(TestMacroRepo, :get_by, 2)
    end
  end

  describe "get_by/3 internal function" do
    setup do
      pool_name = TestDB.unique_pool_name()
      start_supervised!({Cacto.Adubo, {pool_name, TestDB.config()}}, id: pool_name)

      TestDB.setup_users_table(pool_name)
      TestDB.insert_test_users(pool_name)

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
