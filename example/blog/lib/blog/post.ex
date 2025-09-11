defmodule Blog.Post do
  use Cacto.Espinho

  espinho "posts" do
    campo :id, :integer
    campo :title, :string, required: true
    campo :content, :string, required: true
    campo :published, :boolean
    campo :created_at, :datetime
  end
end