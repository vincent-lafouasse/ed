# Base

What `ed` needs that isn't about `ed`. Nothing here imports `Ed`.

- `Extension/`: additions to core types, in core's namespaces (`Bool.thenSome`, `UInt8.isDigit`).
- `Algorithm/`: functions on core's containers, in `My`.
- `Collections/`: containers defined here, along with their functions, in `My`.
- `Order.lean`: the order theory that the proofs use.
- `Nat.lean`: the arithmetic that the proofs use, in `My`.
- `ByteArray.lean`: the `LinearOrder` on `ByteArray`.
- `Combinator.lean`: combining predicates.

A lot of `My` already exists in core or Mathlib. It is redone here to learn how to prove it.

There are two `ByteSlice`s for now. `ed` uses the one in `Extension/`, which wraps core's. The one
in `Collections/` will replace it.

What's left to do is in [Roadmap.md](Roadmap.md).
