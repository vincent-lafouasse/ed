module

@[expose] public section

namespace My

class Preorder (α : Type u) extends LE α, LT α where
  le_refl : ∀ a : α, a ≤ a
  le_trans : ∀ a b c : α, a ≤ b → b ≤ c → a ≤ c
  lt := λ a b => a ≤ b ∧ ¬b ≤ a
  lt_iff_le_not_ge : ∀ a b : α, a < b ↔ a ≤ b ∧ ¬b ≤ a := by intros; rfl

section Preorder

variable {α : Type u} [Preorder α] {a b c : α}

theorem le_refl (a : α) : a ≤ a :=
  Preorder.le_refl a

theorem le_trans : a ≤ b → b ≤ c → a ≤ c :=
  Preorder.le_trans a b c

theorem lt_iff_le_not_ge : a < b ↔ a ≤ b ∧ ¬b ≤ a :=
  Preorder.lt_iff_le_not_ge _ _

end Preorder

def Monotone {α : Type u} {β : Type v} [Preorder α] [Preorder β] (f : α → β) : Prop :=
  ∀ ⦃a b : α⦄, a ≤ b → f a ≤ f b

def StrictMono {α : Type u} {β : Type v} [Preorder α] [Preorder β] (f : α → β) : Prop :=
  ∀ ⦃a b : α⦄, a < b → f a < f b

def Antitone {α : Type u} {β : Type v} [Preorder α] [Preorder β] (f : α → β) : Prop :=
  ∀ ⦃a b : α⦄, a ≤ b → f b ≤ f a

class PartialOrder (α : Type u) extends Preorder α where
  le_antisymm (a b : α) : a ≤ b → b ≤ a → a = b

section PartialOrder

variable {α : Type u} [PartialOrder α] {a b : α}

theorem le_antisymm {α : Type u_1} [PartialOrder α] {a b : α} : a ≤ b → b ≤ a → a = b :=
  PartialOrder.le_antisymm a b

end PartialOrder

class LinearOrder (α : Type u) extends PartialOrder α, Min α, Max α, Ord α where
  le_total (a b : α) : a ≤ b ∨ b ≤ a

end My
