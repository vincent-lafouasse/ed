module

@[expose] public section

namespace My

class Preorder (α : Type u) extends LE α, LT α where
  protected le_refl : ∀ a : α, a ≤ a
  protected le_trans : ∀ a b c : α, a ≤ b → b ≤ c → a ≤ c
  protected lt := λ a b => a ≤ b ∧ ¬b ≤ a
  protected lt_iff_le_not_ge : ∀ a b : α, a < b ↔ a ≤ b ∧ ¬b ≤ a := by intros; rfl

section Preorder

variable {α : Type u} [Preorder α] {a b c : α}

theorem le_refl (a : α) : a ≤ a :=
  Preorder.le_refl a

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

end PartialOrder

class LinearOrder (α : Type u) extends PartialOrder α, Min α, Max α, Ord α where
  protected le_total (a b : α) : a ≤ b ∨ b ≤ a
  toDecidableLE : DecidableLE α
  toDecidableEq : DecidableEq α
  toDecidableLT : DecidableLT α
  protected min_def : ∀ a b, min a b = if a ≤ b then a else b
  protected max_def : ∀ a b, max a b = if a ≤ b then b else a
  -- compare_eq_compareOfLessAndEq : ∀ a b, compare a b = compareOfLessAndEq a b

attribute [instance_reducible, instance 900] LinearOrder.toDecidableLT

attribute [instance_reducible, instance 900] LinearOrder.toDecidableLE

attribute [instance_reducible, instance 900] LinearOrder.toDecidableEq

section LinearOrder

variable {α : Type u} [LinearOrder α] {a b : α}

theorem le_total : ∀ a b : α, a ≤ b ∨ b ≤ a :=
  LinearOrder.le_total

theorem min_def (a b : α) : min a b = if a ≤ b then a else b :=
  LinearOrder.min_def a b

theorem max_def (a b : α) : max a b = if a ≤ b then b else a :=
  LinearOrder.max_def a b

end LinearOrder

end My
