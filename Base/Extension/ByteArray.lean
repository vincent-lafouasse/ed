module

public import Base.Order

@[expose] public section

def ByteArray.ofStringIfAscii? (str : String) : Option ByteArray :=
  if str.all (λ (c : Char) => c.toNat < 128) then .some str.toUTF8 else .none

-- icky allocation but i really can't be bothered
instance : Repr ByteArray where
  reprPrec b _prec :=
    match String.fromUTF8? b with
    | .some text => repr text
    | .none => repr b.toList

-- COWARD LinearOrder
/--
Adapts core's lexicographic order on `ByteArray` to `LinearOrder`, so that the theorems of
`Base.Order` apply to it.
-/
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
