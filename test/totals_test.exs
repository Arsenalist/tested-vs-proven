# Rung 1: example tests. Each one checks one input we picked.
defmodule TotalsTest do
  use ExUnit.Case, async: true

  test "sum of nothing is zero" do
    assert Totals.sum([]) == 0
  end

  test "sum of one item is that item" do
    assert Totals.sum([7]) == 7
  end

  test "sum of items that cancel out is zero" do
    assert Totals.sum([-5, 5]) == 0
  end

  test "sum adds up the items" do
    assert Totals.sum([1, 2, 3]) == 6
  end

  test "sum of two lists added together equals sum of the lists joined" do
    assert Totals.sum([1, 2]) + Totals.sum([3]) == Totals.sum([1, 2] ++ [3])
  end

  test "batched_sum agrees with sum" do
    assert Totals.batched_sum([1, 2, 3]) == Totals.sum([1, 2, 3])
    assert Totals.batched_sum(Enum.to_list(1..1000)) == Totals.sum(Enum.to_list(1..1000))
  end

  # The first version passed the same kind of test, on the lists we picked.
  test "the first batched_sum agrees with sum" do
    assert Wrong.batched_sum([1, 2, 3]) == Totals.sum([1, 2, 3])
    assert Wrong.batched_sum(Enum.to_list(1..100)) == Totals.sum(Enum.to_list(1..100))
  end
end
