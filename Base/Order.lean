module

/-!
Order theory: preorders, partial orders, linear orders.

For practice. Mathlib has all of it, but `ed` doesn't depend on Mathlib.
-/

@[expose] public section

class Preorder (α : Type u) extends LE α, LT α where
  protected le_refl : ∀ a : α, a ≤ a
  protected le_trans : ∀ a b c : α, a ≤ b → b ≤ c → a ≤ c
  protected lt := λ a b => a ≤ b ∧ ¬b ≤ a
  protected lt_iff_le_not_ge : ∀ a b : α, a < b ↔ a ≤ b ∧ ¬b ≤ a := by intros; rfl

section Preorder

variable {α : Type u} [Preorder α] {a b c : α}

theorem le_refl (a : α) : a ≤ a :=
  Preorder.le_refl a

theorem le_rfl {a : α} : a ≤ a :=
  le_refl a

theorem le_trans : a ≤ b → b ≤ c → a ≤ c :=
  Preorder.le_trans a b c

theorem lt_iff_le_not_ge : a < b ↔ a ≤ b ∧ ¬b ≤ a :=
  Preorder.lt_iff_le_not_ge _ _

theorem lt_irrefl (n : α) : ¬n < n := by
  rw [lt_iff_le_not_ge]
  intro ⟨_, not_refl⟩
  exact not_refl (le_refl n)

theorem le_of_eq {a b : α} (hab : a = b) : a ≤ b := by
  subst hab
  exact le_refl a

theorem le_of_lt (h : a < b) : a ≤ b :=
  lt_iff_le_not_ge.mp h |>.left

theorem le_of_eq_or_lt (h : a = b ∨ a < b) : a ≤ b := by
  match h with
  | .inl heq => exact le_of_eq heq
  | .inr hlt => exact le_of_lt hlt

theorem lt_of_le_not_ge (hab : a ≤ b) (hba : ¬b ≤ a) : a < b :=
  lt_iff_le_not_ge.mpr ⟨hab, hba⟩

theorem lt_trans (hab : a < b) (hbc : b < c) : a < c := by
  apply lt_iff_le_not_ge.mpr
  obtain ⟨hab, _⟩ := lt_iff_le_not_ge.mp hab
  obtain ⟨hbc, hcb⟩ := lt_iff_le_not_ge.mp hbc
  have hac := le_trans hab hbc
  have hca : ¬c ≤ a := by
    intro hca
    exact hcb (le_trans hca hab)
  exact And.intro hac hca

variable {β : Type v} [Preorder β]

def Monotone (f : α → β) : Prop :=
  ∀ ⦃a b : α⦄, a ≤ b → f a ≤ f b

def StrictMono (f : α → β) : Prop :=
  ∀ ⦃a b : α⦄, a < b → f a < f b

def Antitone (f : α → β) : Prop :=
  ∀ ⦃a b : α⦄, a ≤ b → f b ≤ f a

end Preorder

class PartialOrder (α : Type u) extends Preorder α where
  protected le_antisymm (a b : α) : a ≤ b → b ≤ a → a = b

section PartialOrder

variable {α : Type u} [PartialOrder α] {a b : α}

theorem le_antisymm : a ≤ b → b ≤ a → a = b :=
  PartialOrder.le_antisymm a b

theorem eq_or_lt_of_le (hab : a ≤ b) : a = b ∨ a < b := by
  match Classical.em (b ≤ a) with
  | .inl hba => exact Or.inl (le_antisymm hab hba)
  | .inr hba => exact Or.inr (lt_of_le_not_ge hab hba)

theorem Decidable.eq_or_lt_of_le [DecidableLE α] (hab : a ≤ b) : a = b ∨ a < b :=
  if hba : (b ≤ a) then
    Or.inl (le_antisymm hab hba)
  else
    Or.inr (lt_of_le_not_ge hab hba)

-- inherits AC; fine but just know it
theorem le_iff_eq_or_lt : a ≤ b ↔ a = b ∨ a < b :=
  Iff.intro eq_or_lt_of_le le_of_eq_or_lt

end PartialOrder

class LinearOrder (α : Type u) extends PartialOrder α, Min α, Max α, Ord α where
  protected le_total (a b : α) : a ≤ b ∨ b ≤ a
  toDecidableLE : DecidableLE α
  toDecidableEq : DecidableEq α
  toDecidableLT : DecidableLT α
  protected min_def : ∀ a b, min a b = if a ≤ b then a else b
  protected max_def : ∀ a b, max a b = if a ≤ b then b else a
  compare_eq_compareOfLessAndEq : ∀ a b, compare a b = compareOfLessAndEq a b

attribute [instance_reducible, instance 900] LinearOrder.toDecidableLT

attribute [instance_reducible, instance 900] LinearOrder.toDecidableLE

attribute [instance_reducible, instance 900] LinearOrder.toDecidableEq

section LinearOrder

variable {α : Type u} [LinearOrder α] {a b : α}

theorem le_total : ∀ a b : α, a ≤ b ∨ b ≤ a :=
  LinearOrder.le_total

theorem lt_of_not_le (h : ¬a ≤ b) : b < a := by
  apply lt_iff_le_not_ge.mpr
  refine And.intro ?_ h
  match le_total a b with
  | .inl hab => contradiction
  | .inr hba => exact hba

theorem le_of_not_lt (h : ¬a < b) : b ≤ a := by
  change a < b → False at h
  match le_total a b with
  | .inr hba => exact hba
  | .inl hab =>
    match Decidable.eq_or_lt_of_le hab with
    | .inl heq => exact le_of_eq heq.symm
    | .inr hlt => exact False.elim (h hlt)

theorem min_def (a b : α) : min a b = if a ≤ b then a else b :=
  LinearOrder.min_def a b

theorem max_def (a b : α) : max a b = if a ≤ b then b else a :=
  LinearOrder.max_def a b

theorem min_le_of_le {c : α} (h : b ≤ c) : min a b ≤ c := by
  rw [min_def]
  if hab : a ≤ b then
    rw [ite_eq_left hab]
    exact le_trans hab h
  else
    rw [ite_eq_right hab]
    exact h

theorem min_eq_left (h : a ≤ b) : min a b = a := by
  rw [min_def]
  exact ite_eq_left h

-- COWARD duplicates min_eq_left, should follow from min_comm
theorem min_eq_right (h : b ≤ a) : min a b = b := by
  rw [min_def]
  if hab : a ≤ b then
    rw [ite_eq_left hab]
    exact le_antisymm hab h
  else
    exact ite_eq_right hab

end LinearOrder
