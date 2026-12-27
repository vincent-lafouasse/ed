module

public import Base.Order

/-!
Adapts core's lexicographic order on `ByteArray` to `LinearOrder`, so that the theorems of
`Base.Order` apply to it.
-/

@[expose] public section

-- COWARD LinearOrder
instance : LinearOrder ByteArray where
  le_refl := sorry
  le_trans := sorry
  lt_iff_le_not_ge := sorry
  le_antisymm := sorry
  le_total := sorry
  toDecidableLE := inferInstance
  toDecidableEq := inferInstance
  toDecidableLT := inferInstance
  min_def := sorry
  max_def := sorry
  compare_eq_compareOfLessAndEq := sorry
