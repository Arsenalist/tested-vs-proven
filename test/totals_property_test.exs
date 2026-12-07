# Rung 2: property tests. StreamData generates 100 random inputs per property.
defmodule TotalsPropertyTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  property "sum(l) + sum(r) == sum(l ++ r)" do
    check all(l <- list_of(integer()), r <- list_of(integer())) do
      assert Totals.sum(l) + Totals.sum(r) == Totals.sum(l ++ r)
    end
  end

  # Passes: StreamData's default lists stay under ~100 items, so the
  # 129th item, where Wrong.batched_sum goes wrong, never shows up.
  property "the first batched_sum agrees with sum" do
    check all(l <- list_of(integer())) do
      assert Wrong.batched_sum(l) == Totals.sum(l)
    end
  end

  # Testing does find it, once you think to generate long lists. Note that
  # `list_of(integer(), min_length: 100, max_length: 1_000)` is not enough:
  # StreamData keeps lengths near min_length, so you pick the length first.
  # Run with: mix test --only long_lists
  @tag :long_lists
  property "the first batched_sum agrees with sum, on long lists" do
    check all(n <- integer(0..1_000), l <- list_of(integer(), length: n)) do
      assert Wrong.batched_sum(l) == Totals.sum(l)
    end
  end

  # The failing test distilled from the proof that wouldn't go through.
  # Tagged so the default run stays green; run with: mix test --only found_by_proof
  @tag :found_by_proof
  test "the first batched_sum keeps the 129th item" do
    list = List.duplicate(1, 129)
    assert Wrong.batched_sum(list) == Totals.sum(list)
  end
end
