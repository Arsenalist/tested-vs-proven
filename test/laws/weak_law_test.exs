# A proof only covers the rule you wrote down. Wrong.count_as_sum counts the
# items instead of adding them, and both sum laws still hold for it, so the
# same proofs go through. The laws were too weak to tell a sum from a count.
defmodule WeakLawTest do
  use ExUnit.Case, async: true
  use Lynx.Case

  laws "count_as_sum passes the sum laws" do
    law(count_empty,
      expects: Wrong.count_as_sum([]) == 0,
      proof: ~LEAN"""
      simp [«count_empty:ensures/0», Elixir.Wrong.«count_as_sum/1», Erlang.erlang.«==/2»]
      """
    )

    law(count_append(l, r),
      requires: is_integer_list(l) and is_integer_list(r),
      expects: Wrong.count_as_sum(l) + Wrong.count_as_sum(r) == Wrong.count_as_sum(l ++ r),
      proof: ~LEAN"""
      have sums (input : Lynx.Term)
          (valid : «is_integer_list/1» input = .ok Lynx.Term.true) :
          ∃ value, Elixir.Wrong.«count_as_sum/1» input = .ok (.integer value) ∧
            ∀ right total, Elixir.Wrong.«count_as_sum/1» right = .ok (.integer total) →
              ∃ joined, Erlang.erlang.«++/2» input right = .ok joined ∧
                Elixir.Wrong.«count_as_sum/1» joined = .ok (.integer (value + total)) := by
        induction input using Elixir.Wrong.«count_as_sum/1».induct with
        | case1 => exact ⟨0, rfl, fun right total returned => ⟨right, rfl, by simpa using returned⟩⟩
        | case2 head tail ih =>
          cases head <;> simp [«is_integer_list/1», Erlang.erlang.«is_integer/1»] at valid
          rename_i value
          obtain ⟨subtotal, returned, append⟩ := ih valid
          refine ⟨1 + subtotal, by simp [Elixir.Wrong.«count_as_sum/1», returned], ?_⟩
          intro right total rightReturned
          obtain ⟨joined, appended, combined⟩ := append right total rightReturned
          refine ⟨.cons (.integer value) joined, by simp [Erlang.erlang.«++/2», appended], ?_⟩
          simp [Elixir.Wrong.«count_as_sum/1», combined, Int.add_assoc]
        | case3 input notNil notCons => simp_all [«is_integer_list/1»]
      have validity : «is_integer_list/1» l = .ok Lynx.Term.true ∧
          «is_integer_list/1» r = .ok Lynx.Term.true := by
        simpa [«count_append:requires/2»] using requires
      obtain ⟨leftSum, leftReturned, append⟩ := sums l validity.1
      obtain ⟨rightSum, rightReturned, _⟩ := sums r validity.2
      obtain ⟨joined, appended, combined⟩ := append r rightSum rightReturned
      simp [«count_append:ensures/2», leftReturned, rightReturned, appended, combined,
        Erlang.erlang.«==/2»]
      """
    )
  end

  defp is_integer_list([h | t]), do: is_integer(h) and is_integer_list(t)
  defp is_integer_list([]), do: true
  defp is_integer_list(_), do: false
end
