defmodule Blog.User do
  use Cacto.Espinho

  espinho "users" do
    campo :id, :integer
    campo :name, :string, required: true
    campo :email, :string, required: true
    campo :active, :boolean
    campo :created_at, :datetime
  end
end