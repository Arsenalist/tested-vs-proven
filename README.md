# Tested vs proven

One small Elixir function, checked three ways: an example test, a property test, and a proof checked by Lean through [Lynx](https://github.com/josevalim/lynx). It goes with the zarar.dev video on what "formally verified" means.

## The example

`Totals.sum/1` adds up a list of integers. `Totals.batched_sum/1` is the "optimized" version: it keeps a running total and counts items in batches of 128 (in real code, the end of a batch is where you'd report progress).

The first version of `batched_sum`, kept in `Wrong.batched_sum/1`, had a bug. When a batch filled up it reset the counter and forgot to add the item, so it dropped the 129th item, the 258th, and so on (every 129th item).

| Rung | File | What it checks | Did it catch the bug? |
|---|---|---|---|
| Example test | `test/totals_test.exs` | the lists we picked (up to 100 items) | no |
| Property test | `test/totals_property_test.exs` | 100 random lists, StreamData's default sizes (under ~100 items) | no |
| Property test, long lists | same file, `--only long_lists` | 100 random lists of 0–1,000 items | yes, once you think to ask for long lists |
| Proof | `test/laws/wrong_batched_laws_test.exs`, `--only found_by_proof` | every list of integers | yes: the proof gets stuck at the full-batch case |

When the proof of `Wrong.batched_sum(l) == Totals.sum(l)` fails, Lean shows the goal it couldn't close:

```
⊢ subtotal = value + subtotal
```

That only holds if the dropped item (`value`) is 0. That goal became an ordinary failing test, `the first batched_sum keeps the 129th item`. The fixed `Totals.batched_sum/1` has the same proof, and it passes (`test/laws/batched_laws_test.exs`).

## Two things a proof doesn't do

**It only covers the rule you wrote down.** `test/laws/sum_laws_test.exs` proves two laws about `sum/1`: the sum of an empty list is 0, and `sum(l) + sum(r) == sum(l ++ r)`. `test/laws/weak_law_test.exs` proves the same two laws about `Wrong.count_as_sum/1`, which counts the items instead of adding them. Both laws hold for a count, so a proof of them can't tell a sum from a count. (Lynx's README makes the same point about `length`.)

**It won't accept "trust me".** `test/laws/sorry_test.exs` "proves" the buggy version with `sorry`, Lean's placeholder for a step you haven't proved. Lynx rejects it: `unexpected axiom: sorryAx`.

## Run it

Needs Elixir 1.18+ and [elan](https://github.com/leanprover/elan) (Lean's toolchain manager). The `lean-toolchain` file pins Lean 4.36.0. The first run builds Lynx's Lean library, which takes a few minutes.

```console
mix deps.get
mix test                          # green: examples, properties, 3 proofs
mix test --only long_lists        # the property test that finds the bug
mix test --only found_by_proof    # the proof that won't go through, and the test it produced
mix test --only rejected          # the sorry proof, rejected
```

Built with Elixir 1.20.4 / OTP 28, Lean 4.36.0, Lynx 0.2.0 and StreamData 1.4.0.
