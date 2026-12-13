defmodule Wrong do
  @moduledoc """
  Versions of `Totals` and `Discount` that look right and aren't.
  """

  @batch 128

  @doc """
  The first version of `Totals.batched_sum/1`. When a batch fills up it
  resets the counter but forgets to add `x`, so it drops the 129th item,
  the 258th, and so on (every 129th item). Example tests and property tests pass; the proof
  that it agrees with `Totals.sum/1` won't go through.
  """
  def batched_sum(list), do: batched_sum(list, 0, 0)

  defp batched_sum([], acc, _seen), do: acc
  defp batched_sum([_x | xs], acc, @batch), do: batched_sum(xs, acc, 0)
  defp batched_sum([x | xs], acc, seen), do: batched_sum(xs, acc + x, seen + 1)

  @doc """
  Not a sum at all: it counts the items. Yet it satisfies both laws we
  prove about `Totals.sum/1`, so those proofs go through for it too.
  """
  def count_as_sum([]), do: 0
  def count_as_sum([_ | xs]), do: 1 + count_as_sum(xs)

  @doc """
  Splits a fixed discount across the lines of a cart by rounding each
  line's share on its own. This is the arithmetic a real checkout of mine
  ran (the same `round(discount * line / subtotal)` per line), reduced to a
  list of line amounts in cents.

  The shares don't always add up to the discount: $10.00 off 3 lines of
  $25.00 gives 333 + 333 + 333 = 999, and across 6 lines it gives 1,002.
  """
  def rounded_split(prices, discount) do
    subtotal = Totals.sum(prices)
    total = min(discount, subtotal)

    if subtotal == 0 do
      Enum.map(prices, fn _ -> 0 end)
    else
      Enum.map(prices, fn price -> round(total * price / subtotal) end)
    end
  end
end
