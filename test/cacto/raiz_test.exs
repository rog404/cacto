defmodule Cacto.RaizTest do
  use ExUnit.Case, async: false

  alias Fixtures.User
  alias Cacto.{Adubo, Broto, Raiz}

  describe "macro generation" do
    test "using Cacto.Raiz generates get_by/1 and insert/1 functions" do
      defmodule TestMacroRepo do
        use Cacto.Raiz, adubo: :test_pool
      end

      assert function_exported?(TestMacroRepo, :get_by, 1)
      assert function_exported?(TestMacroRepo, :insert, 1)
      refute function_exported?(TestMacroRepo, :get_by, 2)
    end
  end

  describe "get_by/3 internal function" do
    setup do
      pool_name = TestDB.unique_pool_name()
      start_supervised!({Adubo, {pool_name, TestDB.config()}}, id: pool_name)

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

  describe "insert/3 internal function" do
    setup do
      pool_name = TestDB.unique_pool_name()
      start_supervised!({Adubo, {pool_name, TestDB.config()}}, id: pool_name)

      TestDB.setup_users_table(pool_name)

      {:ok, pool_name: pool_name}
    end

    test "inserts valid changeset and returns inserted struct", %{pool_name: pool_name} do
      params = %{
        "name" => "New User",
        "email" => "newuser@test.com",
        "age" => "30",
        "active" => "true"
      }

      broto = Cacto.Broto.cast(User, params)

      assert {:ok, user} = Cacto.Raiz.insert(pool_name, User, broto)

      assert %User{} = user
      assert user.name == "New User"
      assert user.email == "newuser@test.com"
      assert user.age == 30
      assert user.active == true
      assert is_integer(user.id)
      assert user.__meta__.state == :loaded
      assert user.__meta__.source == "users"
    end

    test "returns error tuple for invalid changeset", %{pool_name: pool_name} do
      params = %{"name" => "Invalid User"}

      broto = Cacto.Broto.cast(User, params)

      assert {:error, returned_broto} = Cacto.Raiz.insert(pool_name, User, broto)
      assert returned_broto == broto
      refute Cacto.Broto.valid?(returned_broto)
    end

    test "returns error for invalid changeset with required fields missing", %{pool_name: pool_name} do
      broto = Cacto.Broto.cast(User, %{})

      assert {:error, returned_broto} = Cacto.Raiz.insert(pool_name, User, broto)
      assert returned_broto == broto
      refute Cacto.Broto.valid?(returned_broto)
      assert Cacto.Broto.errors(returned_broto) == [email: "is required", name: "is required"]
    end

    test "handles database constraints and returns error", %{pool_name: pool_name} do
      params = %{
        "name" => "Duplicate Email",
        "email" => "duplicate@test.com",
        "age" => "25"
      }

      broto = Cacto.Broto.cast(User, params)

      assert {:ok, _user} = Cacto.Raiz.insert(pool_name, User, broto)

      broto2 =
        Cacto.Broto.cast(User, params)

      assert {:error, error_msg} = Cacto.Raiz.insert(pool_name, User, broto2)
      assert is_binary(error_msg)
      assert error_msg =~ "Database error:"
    end

    test "inserts all schema fields and ignores unknown fields", %{pool_name: pool_name} do
      params = %{
        "name" => "Full User",
        "email" => "full@test.com",
        "age" => "40",
        "salary" => "5000.0",
        "extra_field" => "ignored"
      }

      broto = Cacto.Broto.cast(User, params)

      assert {:ok, user} = Cacto.Raiz.insert(pool_name, User, broto)

      assert user.name == "Full User"
      assert user.email == "full@test.com"
      assert user.age == 40
      assert user.salary == 5000.0 || user.salary == Decimal.new("5000")
      # extra_field é ignorado pois não está no schema
      refute Map.has_key?(user, :extra_field)
    end
  end
end
