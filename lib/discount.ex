defmodule Discount do
  @moduledoc """
  Splitting a fixed discount ("$10 off the order") across the lines of a cart.

  `prices` is one amount per line, in cents. `split/2` returns each line's
  share of the discount, in the same order.

  The rule we want: the shares add up to the discount (or to the cart's
  subtotal, when the discount is bigger than the cart).

  `Wrong.rounded_split/2` is the version that rounds each share on its own.
  """

  @doc "Each line's share of `discount`, in cents. The shares add up to the discount."
  def split(prices, discount) do
    subtotal = Totals.sum(prices)
    shares(prices, min(discount, subtotal), subtotal)
  end

  # `left` is the discount still to hand out, `subtotal` the total of the
  # lines still to come. Each line takes its share of what's left, rounded
  # down, so the last line takes whatever remains.
  defp shares([], _left, _subtotal), do: []
  defp shares([_price | rest], left, 0), do: [0 | shares(rest, left, 0)]

  defp shares([price | rest], left, subtotal) do
    share = div(left * price, subtotal)
    [share | shares(rest, left - share, subtotal - price)]
  end
end
