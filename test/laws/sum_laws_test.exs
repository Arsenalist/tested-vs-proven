# Rung 3: proofs. Each law is checked for every input that meets `requires:`,
# not just the ones a test happens to pick. Lean's kernel checks each proof.
defmodule SumLawsTest do
  use ExUnit.Case, async: true
  use Lynx.Case

  laws "sum" do
    law(sum_empty,
      expects: Totals.sum([]) == 0,
      proof: ~LEAN"""
      simp [«sum_empty:ensures/0», Elixir.Totals.«sum/1», Erlang.erlang.«==/2»]
      """
    )

    law(sum_append(l, r),
      requires: is_integer_list(l) and is_integer_list(r),
      expects: Totals.sum(l) + Totals.sum(r) == Totals.sum(l ++ r),
      proof: ~LEAN"""
      have sums (input : Lynx.Term)
          (valid : «is_integer_list/1» input = .ok Lynx.Term.true) :
          ∃ value, Elixir.Totals.«sum/1» input = .ok (.integer value) ∧
            ∀ right total, Elixir.Totals.«sum/1» right = .ok (.integer total) →
              ∃ joined, Erlang.erlang.«++/2» input right = .ok joined ∧
                Elixir.Totals.«sum/1» joined = .ok (.integer (value + total)) := by
        induction input using Elixir.Totals.«sum/1».induct with
        | case1 => exact ⟨0, rfl, fun right total returned => ⟨right, rfl, by simpa using returned⟩⟩
        | case2 head tail ih =>
          cases head <;> simp [«is_integer_list/1», Erlang.erlang.«is_integer/1»] at valid
          rename_i value
          obtain ⟨subtotal, returned, append⟩ := ih valid
          refine ⟨value + subtotal, by simp [Elixir.Totals.«sum/1», returned], ?_⟩
          intro right total rightReturned
          obtain ⟨joined, appended, combined⟩ := append right total rightReturned
          exact ⟨.cons (.integer value) joined, by simp [Erlang.erlang.«++/2», appended],
            by simp [Elixir.Totals.«sum/1», combined, Int.add_assoc]⟩
        | case3 input notNil notCons => simp_all [«is_integer_list/1»]
      have validity : «is_integer_list/1» l = .ok Lynx.Term.true ∧
          «is_integer_list/1» r = .ok Lynx.Term.true := by
        simpa [«sum_append:requires/2»] using requires
      obtain ⟨leftSum, leftReturned, append⟩ := sums l validity.1
      obtain ⟨rightSum, rightReturned, _⟩ := sums r validity.2
      obtain ⟨joined, appended, combined⟩ := append r rightSum rightReturned
      simp [«sum_append:ensures/2», leftReturned, rightReturned, appended, combined,
        Erlang.erlang.«==/2»]
      """
    )
  end

  defp is_integer_list([h | t]), do: is_integer(h) and is_integer_list(t)
  defp is_integer_list([]), do: true
  defp is_integer_list(_), do: false
end
