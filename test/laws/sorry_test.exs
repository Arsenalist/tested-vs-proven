# An agent can't talk its way past the checker. `sorry` tells Lean
# "trust me, this step holds", and Lynx refuses any proof that uses it
# (or any axiom beyond Lean's standard three).
# Run with: mix test --only rejected
defmodule SorryTest do
  use ExUnit.Case, async: true
  use Lynx.Case

  @moduletag :rejected

  laws "trust me" do
    law(first_batched_agrees(l),
      requires: is_integer_list(l),
      expects: Wrong.batched_sum(l) == Totals.sum(l),
      proof: ~LEAN"""
      sorry
      """
    )
  end

  defp is_integer_list([h | t]), do: is_integer(h) and is_integer_list(t)
  defp is_integer_list([]), do: true
  defp is_integer_list(_), do: false
end
