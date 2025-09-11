defmodule Cacto.BrotoTest do
  use ExUnit.Case
  alias Cacto.Broto
  alias Fixtures.{User, UserWithRequired}

  describe "cast/2 (automatic fields)" do
    test "automatically casts all schema fields" do
      params = %{name: "João", email: "joao@example.com", age: 30, active: true}

      broto = Broto.cast(User, params)

      assert broto.valid? == true
      assert broto.changes == %{name: "João", email: "joao@example.com", age: 30, active: true}
      assert broto.errors == []
    end

    test "ignores unknown fields not in schema" do
      params = %{
        "name" => "Ana",
        "email" => "ana@example.com",
        "unknown_field" => "ignored"
      }

      broto = Broto.cast(User, params)

      assert broto.valid? == true
      assert broto.changes == %{name: "Ana", email: "ana@example.com"}
      refute Map.has_key?(broto.changes, :unknown_field)
    end

    test "automatically validates required fields from schema" do
      params = %{"age" => 30}

      broto = Broto.cast(UserWithRequired, params)

      assert broto.valid? == false
      expected_errors = [
        {:name, "is required"},
        {:email, "is required"}
      ]
      assert Enum.sort(broto.errors) == Enum.sort(expected_errors)
    end

    test "validates field types and marks as invalid for type errors" do
      params = %{"name" => "Carlos", "email" => "carlos@test.com", "age" => "not_a_number"}

      broto = Broto.cast(User, params)

      assert broto.valid? == false
      assert broto.changes == %{name: "Carlos", email: "carlos@test.com"}
      assert broto.errors == [age: "invalid integer"]
    end

    test "casts boolean values correctly" do
      test_cases = [
        {"true", true},
        {"false", false},
        {"1", true},
        {"0", false},
        {true, true},
        {false, false}
      ]

      for {input, expected} <- test_cases do
        params = %{"name" => "Test", "email" => "test@test.com", "active" => input}
        broto = Broto.cast(User, params)

        assert broto.valid? == true
        assert broto.changes == %{name: "Test", email: "test@test.com", active: expected}
      end
    end

    test "casts integer values from strings" do
      params = %{"name" => "Test", "email" => "test@test.com", "age" => "42"}

      broto = Broto.cast(User, params)

      assert broto.valid? == true
      assert broto.changes == %{name: "Test", email: "test@test.com", age: 42}
    end

    test "fails with invalid schema" do
      assert_raise ArgumentError, ~r/is not a valid Espinho schema/, fn ->
        Broto.cast(String, %{})
      end
    end
  end


  describe "helper functions" do
    test "valid?/1 returns changeset validity" do
      valid_broto = Broto.cast(User, %{"name" => "Valid", "email" => "valid@test.com"})
      invalid_broto = Broto.cast(User, %{"name" => "Invalid", "email" => "invalid@test.com", "age" => "invalid"})

      assert Broto.valid?(valid_broto) == true
      assert Broto.valid?(invalid_broto) == false
    end

    test "errors/1 returns changeset errors" do
      broto = Broto.cast(User, %{"name" => "Test", "email" => "test@test.com", "age" => "invalid"})

      assert Broto.errors(broto) == [age: "invalid integer"]
    end

    test "changes/1 returns changeset changes" do
      broto = Broto.cast(User, %{"name" => "Test", "email" => "test@test.com"})

      assert Broto.changes(broto) == %{name: "Test", email: "test@test.com"}
    end
  end

  describe "automatic required field validation" do
    test "automatically validates required fields defined in schema" do
      params = %{"name" => "João", "email" => "joao@example.com", "age" => 30}
      
      broto = Broto.cast(UserWithRequired, params)
      
      assert broto.valid? == true
      assert broto.errors == []
      assert broto.required == [:email, :name]
    end

    test "fails when required field is missing" do
      params = %{"name" => "João", "age" => 30}
      
      broto = Broto.cast(UserWithRequired, params)
      
      assert broto.valid? == false
      assert broto.errors == [email: "is required"]
      assert broto.required == [:email, :name]
    end

    test "fails when required field is nil" do
      params = %{"name" => "João", "email" => nil, "age" => 30}
      
      broto = Broto.cast(UserWithRequired, params)
      
      assert broto.valid? == false
      assert broto.errors == [email: "is required"]
    end

    test "accumulates required errors with cast errors" do
      params = %{"age" => "not_a_number"}
      
      broto = Broto.cast(UserWithRequired, params)
      
      assert broto.valid? == false
      expected_errors = [
        {:name, "is required"},
        {:email, "is required"},
        {:age, "invalid integer"}
      ]
      assert Enum.sort(broto.errors) == Enum.sort(expected_errors)
    end

    test "passes when required field exists in original data struct" do
      existing_user = %UserWithRequired{name: "Existing", email: "existing@example.com"}
      params = %{"age" => 30}
      
      broto = Broto.cast(existing_user, params)
      
      assert broto.valid? == true
      assert broto.errors == []
    end
  end
end