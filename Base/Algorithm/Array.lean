module

public import Base.Nat
public import Base.Order

/-!
Folds and searches on core's `Array`.

For practice, with termination and bounds proved by hand. Core's versions are just as good.
-/

@[expose] public section

namespace My.Array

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
    exact My.Nat.sub_lt_sub_left hi inBounds

def foldr {α : Type u} {β : Type v} (f : α → β → β) (init : β) (xs : Array α)
    (start : Nat := xs.size) (stop : Nat := 0) : β :=
  if bad_start : start > xs.size then init
  else
    have good_start : start ≤ xs.size := le_of_not_lt bad_start
    go init start good_start
where go (acc : β) (start : Nat) (start_le_sz : start ≤ xs.size) :=
  if start_gt_stop : stop < start then
    have goes_down : start.pred < start := My.Nat.pred_lt_of_lt start_gt_stop
    have in_bounds : start.pred < xs.size := le_trans goes_down start_le_sz
    go (f (xs[start.pred]'in_bounds) acc) start.pred (le_of_lt in_bounds)
  else
    acc
  termination_by start
  decreasing_by exact goes_down

def find? {α : Type u} (pred : α → Bool) (xs : Array α) : Option α :=
  go 0
where
  go (i : Nat) :=
    if inBounds : i < xs.size then
      if pred (xs[i]'inBounds) then
        .some xs[i]
      else
        go (i + 1)
    else
      .none
  termination_by xs.size - i
  decreasing_by exact My.Nat.sub_lt_sub_left (My.Nat.lt_succ i) inBounds

end My.Array
