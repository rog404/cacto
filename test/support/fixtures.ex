defmodule Fixtures do
  defmodule User do
    use Cacto.Espinho

    espinho "users" do
      campo(:id, :integer)
      campo(:name, :string)
      campo(:email, :string)
      campo(:age, :integer)
      campo(:salary, :float)
      campo(:active, :boolean)
      campo(:birth_date, :date)
      campo(:created_at, :datetime)
    end
  end

  defmodule Post do
    use Cacto.Espinho

    espinho "posts" do
      campo(:id, :integer)
      campo(:title, :string)
      campo(:content, :string)
      campo(:published, :boolean)
      campo(:published_at, :datetime)
    end
  end
end
