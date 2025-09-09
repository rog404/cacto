defmodule Blog.Post do
  use Cacto.Espinho

  espinho "posts" do
    campo :id, :integer
    campo :title, :string
    campo :content, :string
    campo :published, :boolean
    campo :created_at, :datetime
  end
end