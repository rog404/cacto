defmodule Cacto.EspinhoTest do
  use ExUnit.Case, async: true

  alias Fixtures.{Post, User, UserWithRequired}

  describe "espinho definition" do
    test "defines source table name" do
      assert User.__espinho__(:source) == "users"
      assert Post.__espinho__(:source) == "posts"
    end

    test "defines field list" do
      expected_user_fields = [
        :id,
        :name,
        :email,
        :age,
        :salary,
        :active,
        :birth_date,
        :created_at
      ]

      assert User.__espinho__(:campos) == expected_user_fields

      expected_post_fields = [:id, :title, :content, :published, :published_at]
      assert Post.__espinho__(:campos) == expected_post_fields
    end

    test "stores field types" do
      assert User.__espinho__(:tipo, :name) == :string
      assert User.__espinho__(:tipo, :age) == :integer
      assert User.__espinho__(:tipo, :salary) == :float
      assert User.__espinho__(:tipo, :active) == :boolean
      assert User.__espinho__(:tipo, :birth_date) == :date
      assert User.__espinho__(:tipo, :created_at) == :datetime
    end

    test "returns nil for unknown field types" do
      assert User.__espinho__(:tipo, :unknown_field) == nil
    end

    test "retrieves all field types" do
      field_types = User.__espinho__(:tipos_campos)

      assert field_types[:name] == :string
      assert field_types[:age] == :integer
      assert field_types[:active] == :boolean
      assert map_size(field_types) == 8
    end
  end

  describe "struct creation" do
    test "creates struct with defined fields" do
      user = %User{}

      assert Map.has_key?(user, :id)
      assert Map.has_key?(user, :name)
      assert Map.has_key?(user, :email)
      assert Map.has_key?(user, :age)
      assert Map.has_key?(user, :salary)
      assert Map.has_key?(user, :active)
      assert Map.has_key?(user, :birth_date)
      assert Map.has_key?(user, :created_at)
      assert Map.has_key?(user, :__meta__)
    end

    test "initializes fields with nil values" do
      user = %User{}

      assert user.name == nil
      assert user.email == nil
      assert user.age == nil
      assert user.active == nil
    end

    test "accepts initial field values" do
      user = %User{
        name: "Dani",
        email: "daniel@infleet.com",
        age: 34,
        active: true
      }

      assert user.name == "Dani"
      assert user.email == "daniel@infleet.com"
      assert user.age == 34
      assert user.active == true
    end
  end

  describe "field type validation" do
    test "field type validation" do
      assert_raise ArgumentError, "invalid type: :unsupported", fn ->
        defmodule InvalidEspinho do
          use Cacto.Espinho

          espinho "invalid" do
            campo(:bad_field, :unsupported)
          end
        end
      end
    end

    test "accepts all supported field types" do
      defmodule EspinhoTodosTipos do
        use Cacto.Espinho

        espinho "all_types" do
          campo(:string_field, :string)
          campo(:integer_field, :integer)
          campo(:float_field, :float)
          campo(:boolean_field, :boolean)
          campo(:date_field, :date)
          campo(:datetime_field, :datetime)
        end
      end

      assert EspinhoTodosTipos.__espinho__(:source) == "all_types"
      assert length(EspinhoTodosTipos.__espinho__(:campos)) == 6
    end
  end

  describe "required fields" do
    test "defines required fields correctly" do
      assert UserWithRequired.__espinho__(:campos_obrigatorios) == [:email, :name]
    end

    test "normal User now has required fields" do
      assert User.__espinho__(:campos_obrigatorios) == [:email, :name]
    end
  end
end
