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
      go (f (xs[upper.pred]'in_bounds) acc) upper.pred (My.Nat.le_of_lt in_bounds)
  termination_by upper
  decreasing_by exact goes_down

-- yay more order theory
theorem lt_of_not_le {α : Type u} [LinearOrder α] {a b : α} (h : ¬a ≤ b) : b < a := by
  apply lt_iff_le_not_ge.mpr
  refine And.intro ?_ h
  match le_total a b with
  | .inl hab => contradiction
  | .inr hba => exact hba

-- ok i thought i needed this but what i need is le_iff_eq_or_lt; oh well
-- ok i do actually need it, it's 1/4 of le_iff_eq_or_lt
theorem le_of_lt {α : Type u} [Preorder α] {a b : α} (h : a < b) : a ≤ b :=
  lt_iff_le_not_ge.mp h |>.left

theorem le_of_eq_or_lt {α : Type u} [Preorder α] {a b : α} (h : a = b ∨ a < b) : a ≤ b := by
  match h with
  | .inl heq => exact le_of_eq heq
  | .inr hlt => exact le_of_lt hlt

theorem lt_of_le_not_ge {α : Type u} [Preorder α] {a b : α} (hab : a ≤ b) (hba : ¬b ≤ a) : a < b :=
  lt_iff_le_not_ge.mpr ⟨hab, hba⟩

theorem eq_or_lt_of_le {α : Type u} [PartialOrder α] {a b : α} (hab : a ≤ b) : a = b ∨ a < b := by
  match Classical.em (b ≤ a) with
  | .inl hba => exact Or.inl (le_antisymm hab hba)
  | .inr hba => exact Or.inr (lt_of_le_not_ge hab hba)

theorem Decidable.eq_or_lt_of_le {α : Type u} [PartialOrder α] {a b : α} [DecidableLE α] (hab : a ≤ b) :
a = b ∨ a < b :=
  if hba : (b ≤ a) then
    Or.inl (le_antisymm hab hba)
  else
    Or.inr (lt_of_le_not_ge hab hba)

-- inherits AC; fine but just know it
theorem le_iff_eq_or_lt {α : Type u} [PartialOrder α] {a b : α} : a ≤ b ↔ a = b ∨ a < b :=
  Iff.intro eq_or_lt_of_le le_of_eq_or_lt

#print axioms le_iff_eq_or_lt

theorem le_of_not_lt {α : Type u} [LinearOrder α] {a b : α} (h : ¬a < b) : b ≤ a := by
  change a < b → False at h
  match le_total a b with
  | .inr hba => exact hba
  | .inl hab =>
    match Decidable.eq_or_lt_of_le hab with
    | .inl heq => exact le_of_eq heq.symm
    | .inr hlt => exact False.elim (h hlt)

#print axioms le_of_not_lt

def foldr {α : Type u} {β : Type v} (f : α → β → β) (init : β) (xs : Array α)
   (start : Nat := xs.size) (stop : Nat := 0) : β :=
  if bad_start : stop > xs.size then init else
    if bad_stop : start ≤ stop then init else
      have good_stop : stop < start := lt_of_not_le bad_stop
      have good_start : start ≤ xs.size := by sorry
      have stop_ge_zero := My.Nat.zero_le stop
      sorry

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
