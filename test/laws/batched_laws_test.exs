# The fixed batched_sum agrees with sum for every list of integers.
defmodule BatchedLawsTest do
  use ExUnit.Case, async: true
  use Lynx.Case

  laws "batched_sum agrees with sum" do
    law(batched_agrees(l),
      requires: is_integer_list(l),
      expects: Totals.batched_sum(l) == Totals.sum(l),
      proof: ~LEAN"""
      have go (input : Lynx.Term)
          (valid : «is_integer_list/1» input = .ok Lynx.Term.true) :
          ∃ value, Elixir.Totals.«sum/1» input = .ok (.integer value) ∧
            ∀ acc seen : Int,
              Elixir.Totals.«batched_sum/3» input (.integer acc) (.integer seen) =
                .ok (.integer (acc + value)) := by
        induction input using Elixir.Totals.«sum/1».induct with
        | case1 => exact ⟨0, rfl, fun acc seen => by simp [Elixir.Totals.«batched_sum/3»]⟩
        | case2 head tail ih =>
          cases head <;> simp [«is_integer_list/1», Erlang.erlang.«is_integer/1»] at valid
          rename_i value
          obtain ⟨subtotal, returned, batched⟩ := ih valid
          refine ⟨value + subtotal, by simp [Elixir.Totals.«sum/1», returned], ?_⟩
          intro acc seen
          by_cases full : seen = 128
          · subst full
            simp [Elixir.Totals.«batched_sum/3», batched, Int.add_assoc]
          · rw [Elixir.Totals.«batched_sum/3»]
            simp [batched, Int.add_assoc]
            intro same
            cases same
            exact full rfl
        | case3 input notNil notCons => simp_all [«is_integer_list/1»]
      have valid : «is_integer_list/1» l = .ok Lynx.Term.true := by
        simpa [«batched_agrees:requires/1»] using requires
      obtain ⟨total, summed, batched⟩ := go l valid
      simp [«batched_agrees:ensures/1», Elixir.Totals.«batched_sum/1», summed, batched,
        Erlang.erlang.«==/2»]
      """
    )
  end

  defp is_integer_list([h | t]), do: is_integer(h) and is_integer_list(t)
  defp is_integer_list([]), do: true
  defp is_integer_list(_), do: false
end
