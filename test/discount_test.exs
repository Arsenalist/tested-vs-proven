# Splitting a $10.00 discount across the lines of a cart. The rule: the
# shares add up to the discount.
defmodule DiscountTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  # The example test the rounding version shipped with: amounts that
  # divide evenly.
  test "the rounding split shares a discount in proportion" do
    assert Wrong.rounded_split([6000, 4000], 2000) == [1200, 800]
  end

  test "split shares a discount in proportion" do
    assert Discount.split([6000, 4000], 2000) == [1200, 800]
  end

  test "split gives the leftover cent to a later line" do
    assert Discount.split([2500, 2500, 2500], 1000) == [333, 333, 334]
  end

  property "split: the shares add up to the discount" do
    check all(
            prices <- list_of(integer(0..50_000)),
            discount <- integer(0..100_000)
          ) do
      assert Totals.sum(Discount.split(prices, discount)) == min(discount, Totals.sum(prices))
    end
  end

  # 3 tickets at $25.00 and a $10.00 code: each line rounds to 333.
  # Run with: mix test --only off_by_a_cent
  @tag :off_by_a_cent
  test "the rounding split: 3 equal lines add up to the discount" do
    shares = Wrong.rounded_split([2500, 2500, 2500], 1000)
    assert Totals.sum(shares) == 1000
  end

  @tag :off_by_a_cent
  property "the rounding split: the shares add up to the discount" do
    check all(
            prices <- list_of(integer(0..50_000)),
            discount <- integer(0..100_000)
          ) do
      assert Totals.sum(Wrong.rounded_split(prices, discount)) ==
               min(discount, Totals.sum(prices))
    end
  end
end
