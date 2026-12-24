module

@[expose] public section

namespace My.Array

-- COWARD foldl
def foldl {α : Type u} {β : Type v} (f : β → α → β) (init : β) (xs : Array α) : β :=
  sorry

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
