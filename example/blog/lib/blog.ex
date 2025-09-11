defmodule Blog do
  @moduledoc """
  Blog example application demonstrating Cacto v0.2 features.

  This example showcases the new Broto (Changeset) module and enhanced 
  Raiz (Repository) with insert capabilities.
  """

  @doc """
  Runs the blog example demonstrating Cacto features.

  ## Examples

      iex> Blog.run()
      # Demonstrates creating users and posts with validation
      :ok

  """
  def run do
    Blog.Example.run()
  end

  @doc """
  Legacy hello function.
  """
  def hello do
    :world
  end
end
