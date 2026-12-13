# The shares of a discount add up to the discount, for every cart.
defmodule DiscountLawsTest do
  use ExUnit.Case, async: true
  use Lynx.Case

  laws "discount split" do
    law(shares_add_up(prices, discount),
      requires: is_price_list(prices) and is_integer(discount) and discount >= 0,
      expects: Totals.sum(Discount.split(prices, discount)) == min(discount, Totals.sum(prices)),
      proof: ~LEAN"""
      have go (input : Lynx.Term)
          (valid : «is_price_list/1» input = .ok Lynx.Term.true) :
          ∃ subtotal : Int, Elixir.Totals.«sum/1» input = .ok (.integer subtotal) ∧ 0 ≤ subtotal ∧
            ∀ left : Int, ∃ shares,
              Elixir.Discount.«shares/3» input (.integer left) (.integer subtotal) = .ok shares ∧
                Elixir.Totals.«sum/1» shares =
                  .ok (.integer (if subtotal = 0 then 0 else left)) := by
        induction input using Elixir.Totals.«sum/1».induct with
        | case1 =>
          exact ⟨0, rfl, by omega, fun left =>
            ⟨.nil, by simp [Elixir.Discount.«shares/3»], by simp [Elixir.Totals.«sum/1»]⟩⟩
        | case2 head tail ih =>
          cases head <;> simp [«is_price_list/1», Erlang.erlang.«is_integer/1»] at valid
          rename_i price
          obtain ⟨nonneg, validTail⟩ := valid
          obtain ⟨rest, returned, restNonneg, split⟩ := ih validTail
          refine ⟨price + rest, by simp [Elixir.Totals.«sum/1», returned], by omega, ?_⟩
          intro left
          by_cases empty : price + rest = 0
          · have priceZero : price = 0 := by omega
            have restZero : rest = 0 := by omega
            subst priceZero restZero
            obtain ⟨shares, ran, summed⟩ := split left
            exact ⟨.cons (.integer 0) shares, by simp [Elixir.Discount.«shares/3», ran],
              by simp [Elixir.Totals.«sum/1», summed]⟩
          · obtain ⟨shares, ran, summed⟩ := split (left - (left * price).tdiv (price + rest))
            refine ⟨.cons (.integer ((left * price).tdiv (price + rest))) shares, ?_, ?_⟩
            · rw [Elixir.Discount.«shares/3»]
              · have cancel : price + rest - price = rest := by omega
                simp [Erlang.erlang.«div/2_integers» _ _ empty, cancel, ran]
              · intro same
                exact empty (Lynx.Term.integer.inj same)
            · by_cases last : rest = 0
              · subst last
                have nonzero : price ≠ 0 := by omega
                simp [Elixir.Totals.«sum/1», summed, Int.mul_tdiv_cancel _ nonzero]
                omega
              · simp [Elixir.Totals.«sum/1», summed, empty, last]
                omega
        | case3 input notNil notCons => simp_all [«is_price_list/1»]
      simp [«shares_add_up:requires/2»] at requires
      obtain ⟨⟨valid, isInteger⟩, nonneg⟩ := requires
      obtain ⟨subtotal, summed, subtotalNonneg, split⟩ := go prices valid
      cases discount <;> simp [Erlang.erlang.«is_integer/1»] at isInteger
      rename_i amount
      simp at nonneg
      simp [«shares_add_up:ensures/2», Elixir.Discount.«split/2», summed, Erlang.erlang.«min/2»]
      by_cases capped : (compare amount subtotal).isLE = true
      · obtain ⟨shares, ran, total⟩ := split amount
        have fits : amount ≤ subtotal := by simpa [Int.isLE_compare] using capped
        simp only [ite_eq_left capped]
        by_cases empty : subtotal = 0
        · have none : amount = 0 := by omega
          subst empty none
          simp [ran, total]
        · simp [ran, total, empty]
      · obtain ⟨shares, ran, total⟩ := split subtotal
        simp only [ite_eq_right capped]
        by_cases empty : subtotal = 0
        · subst empty
          simp [ran, total]
        · simp [ran, total, empty]
      """
    )
  end

  defp is_price_list([h | t]), do: is_integer(h) and h >= 0 and is_price_list(t)
  defp is_price_list([]), do: true
  defp is_price_list(_), do: false
end
