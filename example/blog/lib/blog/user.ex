defmodule Blog.User do
  use Cacto.Espinho

  espinho "users" do
    campo :id, :integer
    campo :name, :string
    campo :email, :string
    campo :active, :boolean
    campo :created_at, :datetime
  end
end