defmodule Wrong do
  @moduledoc """
  Two versions of `Totals` that look right and aren't.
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
end
