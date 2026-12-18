defmodule WorkhorseDomainTest do
  use ExUnit.Case
  doctest WorkhorseDomain

  test "greets the world" do
    assert WorkhorseDomain.hello() == :world
  end
end
