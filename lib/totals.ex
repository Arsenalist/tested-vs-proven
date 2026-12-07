defmodule Totals do
  @moduledoc """
  The running example: adding up a list of integers.

    * `sum/1` is the obvious recursive version.
    * `batched_sum/1` is the "optimized" version. It walks the list keeping a
      running total and a count of items in the current batch of 128 (in real
      code, the end of a batch is where you'd report progress or yield).

  `Wrong` holds the versions that look right and aren't.
  """

  @batch 128

  @doc "Adds up a list of integers."
  def sum([]), do: 0
  def sum([x | xs]), do: x + sum(xs)

  @doc "Adds up a list of integers, in batches of #{@batch}."
  def batched_sum(list), do: batched_sum(list, 0, 0)

  defp batched_sum([], acc, _seen), do: acc
  # A full batch: start a new one, with x as its first item.
  defp batched_sum([x | xs], acc, @batch), do: batched_sum(xs, acc + x, 1)
  defp batched_sum([x | xs], acc, seen), do: batched_sum(xs, acc + x, seen + 1)
end
