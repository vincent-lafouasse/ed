module

import Base.Nat

@[expose] public section

namespace My.Array

-- COWARD foldl: still needs explicit termination proof or else i'm still a coward that cops out
def foldl {α : Type u} {β : Type v} (f : β → α → β) (init : β) (xs : Array α) : β :=
  go init 0
where
  go (acc : β) (i : Nat) :=
    if inBounds : i < xs.size then
      go (f acc (xs[i]'inBounds)) (i + 1)
    else
      acc
  termination_by xs.size - i
  decreasing_by
    show xs.size - (i + 1) < xs.size - i -- the game, mrs hudson, is on
    have hi : i < i + 1 := My.Nat.lt_succ i
    suffices i < i + 1 from My.Nat.sub_lt_sub_left hi inBounds
    exact My.Nat.lt_succ i

-- COWARD foldr
def foldr {α : Type u} {β : Type v} (f : α → β → β) (init : β) (xs : Array α) : β :=
  sorry

-- COWARD find?
def find? {α : Type u} (pred : α → Bool) (xs : Array α) : Option α :=
  sorry

-- COWARD map
def map {α : Type u} {β : Type v} (f : α → β) (xs : Array α) : Array β :=
  sorry

end My.Array
