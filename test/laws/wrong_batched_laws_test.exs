# The same proof, pointed at the first batched_sum. It can't go through,
# because the law is false: Lean stops at the full-batch case, the 129th
# item. That's where the failing test in totals_property_test.exs came from.
# Run with: mix test --only found_by_proof
defmodule WrongBatchedLawsTest do
  use ExUnit.Case, async: true
  use Lynx.Case

  @moduletag :found_by_proof

  laws "the first batched_sum agrees with sum" do
    law(batched_agrees(l),
      requires: is_integer_list(l),
      expects: Wrong.batched_sum(l) == Totals.sum(l),
      proof: ~LEAN"""
      have go (input : Lynx.Term)
          (valid : «is_integer_list/1» input = .ok Lynx.Term.true) :
          ∃ value, Elixir.Totals.«sum/1» input = .ok (.integer value) ∧
            ∀ acc seen : Int,
              Elixir.Wrong.«batched_sum/3» input (.integer acc) (.integer seen) =
                .ok (.integer (acc + value)) := by
        induction input using Elixir.Totals.«sum/1».induct with
        | case1 => exact ⟨0, rfl, fun acc seen => by simp [Elixir.Wrong.«batched_sum/3»]⟩
        | case2 head tail ih =>
          cases head <;> simp [«is_integer_list/1», Erlang.erlang.«is_integer/1»] at valid
          rename_i value
          obtain ⟨subtotal, returned, batched⟩ := ih valid
          refine ⟨value + subtotal, by simp [Elixir.Totals.«sum/1», returned], ?_⟩
          intro acc seen
          by_cases full : seen = 128
          · subst full
            simp [Elixir.Wrong.«batched_sum/3», batched, Int.add_assoc]
          · rw [Elixir.Wrong.«batched_sum/3»]
            simp [batched, Int.add_assoc]
            intro same
            cases same
            exact full rfl
        | case3 input notNil notCons => simp_all [«is_integer_list/1»]
      have valid : «is_integer_list/1» l = .ok Lynx.Term.true := by
        simpa [«batched_agrees:requires/1»] using requires
      obtain ⟨total, summed, batched⟩ := go l valid
      simp [«batched_agrees:ensures/1», Elixir.Wrong.«batched_sum/1», summed, batched,
        Erlang.erlang.«==/2»]
      """
    )
  end

  defp is_integer_list([h | t]), do: is_integer(h) and is_integer_list(t)
  defp is_integer_list([]), do: true
  defp is_integer_list(_), do: false
end
