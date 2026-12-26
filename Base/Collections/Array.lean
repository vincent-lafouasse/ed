module

public import Base.Nat
import Base.Bool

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

theorem le_of_eq {a b : Nat} (hab : a = b) : a ≤ b := by
  subst hab
  exact le_refl a

def foldr {α : Type u} {β : Type v} (f : α → β → β) (init : β) (xs : Array α) : β :=
    -- (start : Nat := xs.size) (stop : Nat := 0) : β :=
  go init xs.size (le_refl xs.size)
where
  go (acc : β) (upper : Nat) (upper_le_sz : upper ≤ xs.size) :=
    if hnz : upper = 0 then acc else
      have hnz : upper ≠ 0 := by intro h'; exact hnz h'
      have goes_down : upper.pred < upper := by
        have h : upper.pred + 1 = upper := My.Nat.succ_pred hnz
        exact le_of_eq h
      have in_bounds : upper.pred < xs.size :=
        le_trans goes_down upper_le_sz
      go (f (xs[upper.pred]'in_bounds) acc) upper.pred (My.Nat.le_of_lt in_bounds)
  termination_by upper
  decreasing_by exact goes_down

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
