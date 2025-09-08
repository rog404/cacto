defmodule CactoTest do
  use ExUnit.Case
  doctest Cacto

  test "greets the world" do
    assert Cacto.hello() == :world
  end
end
