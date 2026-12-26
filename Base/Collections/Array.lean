module

public import Base.Nat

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

def foldr_baby_mode {α : Type u} {β : Type v} (f : α → β → β) (init : β) (xs : Array α) : β :=
  -- (start : Nat := xs.size) (stop : Nat := 0) : β :=
  go init xs.size (le_refl xs.size)
where go (acc : β) (upper : Nat) (upper_le_sz : upper ≤ xs.size) :=
  if hnz : upper = 0 then acc else
    have goes_down : upper.pred < upper := le_of_eq <| My.Nat.succ_pred hnz
    have in_bounds : upper.pred < xs.size := le_trans goes_down upper_le_sz
    go (f (xs[upper.pred]'in_bounds) acc) upper.pred (le_of_lt in_bounds)
  termination_by upper
  decreasing_by exact goes_down

def foldr {α : Type u} {β : Type v} (f : α → β → β) (init : β) (xs : Array α)
   (start : Nat := xs.size) (stop : Nat := 0) : β :=
  if bad_start : start > xs.size then init else
    if bad_stop : start ≤ stop then init else
      have good_stop : stop < start := lt_of_not_le bad_stop
      have good_start : start ≤ xs.size := le_of_not_lt bad_start
      have stop_ge_zero := My.Nat.zero_le stop
      go init start good_start
where go (acc : β) (start : Nat) (start_le_sz : start ≤ xs.size) :=
  if start_ge_stop : stop < start then
    have start_ne_zero : start ≠ 0 := sorry
    have goes_down : start.pred < start := le_of_eq <| My.Nat.succ_pred start_ne_zero
    have in_bounds : start.pred < xs.size := le_trans goes_down start_le_sz
    go (f (xs[start.pred]'in_bounds) acc) start.pred (le_of_lt in_bounds)
  else
    acc

def find? {α : Type u} (pred : α → Bool) (xs : Array α) : Option α :=
  go 0
where
  go (i : Nat) :=
    if inBounds : i < xs.size then
      if pred (xs[i]'inBounds) then
        some xs[i]
      else
        go (i + 1)
    else
      none
  termination_by xs.size - i
  decreasing_by
    exact My.Nat.sub_lt_sub_left (My.Nat.lt_succ i) inBounds

-- COWARD map
def map {α : Type u} {β : Type v} (f : α → β) (xs : Array α) : Array β :=
  sorry

end My.Array
