module

public import Base.Order

@[expose] public section

def ByteArray.ofStringIfAscii? (str : String) : Option ByteArray :=
  if str.all (λ (c : Char) => c.toNat < 128) then some str.toUTF8 else none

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

-- COWARD i'm only doing this because i'm deferring a macro for literals

def ByteArray.mkArray0 : ByteArray :=
  emptyWithCapacity 0

def ByteArray.mkArray1 (a₁ : UInt8) : ByteArray :=
  (emptyWithCapacity 1).push a₁

def ByteArray.mkArray2 (a₁ a₂ : UInt8) : ByteArray :=
  ((emptyWithCapacity 2).push a₁).push a₂

def ByteArray.mkArray3 (a₁ a₂ a₃ : UInt8) : ByteArray :=
  (((emptyWithCapacity 3).push a₁).push a₂).push a₃

def ByteArray.mkArray4 (a₁ a₂ a₃ a₄ : UInt8) : ByteArray :=
  ((((emptyWithCapacity 4).push a₁).push a₂).push a₃).push a₄
