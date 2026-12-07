defmodule TestedVsProvenTest do
  use ExUnit.Case
  doctest TestedVsProven

  test "greets the world" do
    assert TestedVsProven.hello() == :world
  end
end
