module

public import Base.Nat
public import Base.Combinator

/-!
A view into a `ByteArray`.

For a good reason: core doesn't expose the definitions of `ByteSlice.size` and `ByteSlice.slice`, so
nothing can be proved about them from another module.
-/

@[expose] public section

namespace My

structure ByteSlice where
  protected inner : ByteArray
  protected start : Nat
  protected stop : Nat
  protected lawful_stop : stop ≤ inner.size
  protected lawful_start : start ≤ stop

namespace ByteSlice

def ofByteArray (bytes : ByteArray) : ByteSlice where
  inner := bytes
  start := 0
  stop := bytes.size
  lawful_stop := le_refl bytes.size
  lawful_start := My.Nat.zero_le bytes.size

def empty : ByteSlice :=
  ofByteArray ByteArray.empty

instance : Coe ByteArray ByteSlice where
  coe := ofByteArray

def toByteArray (s : ByteSlice) : ByteArray :=
  s.inner.extract s.start s.stop

def size (s : ByteSlice) : Nat :=
  s.stop - s.start

theorem stop_eq_start_add_size (s : ByteSlice) : s.stop = s.start + s.size := by
  rw [size]
  apply Eq.symm
  apply My.Nat.add_sub_of_le
  exact s.lawful_start

instance : GetElem ByteSlice Nat UInt8 (λ s i => i < s.size) where
  getElem s i h :=
    have h : s.start + i < s.stop := by
      rw [stop_eq_start_add_size]
      exact My.Nat.add_left_strictMono s.start h
    -- COWARD prove Preorder.lt_of_lt_of_le (and lt_of_le_of_lt) instead of relying on Nat's lt
    have in_bounds : s.start + i < s.inner.size := le_trans h s.lawful_stop
    s.inner[s.start + i]'in_bounds

def isEmpty (s : ByteSlice) : Bool :=
  s.start == s.stop

def slice (s : ByteSlice) (start : Nat := 0) (stop : Nat := s.size) : ByteSlice :=
  let clamped_stop := min stop s.size
  let clamped_start := min start clamped_stop
  let actual_start := s.start + clamped_start
  let actual_stop := s.start + clamped_stop
  have lawful_stop : actual_stop ≤ s.inner.size :=
    have h : min stop s.size ≤ s.size := min_le_of_le le_rfl
    have h : actual_stop ≤ s.stop := by
      rw [stop_eq_start_add_size s]
      exact My.Nat.add_left_mono s.start h
    le_trans h s.lawful_stop
  have lawful_start : actual_start ≤ actual_stop :=
    have h : min start clamped_stop ≤ clamped_stop := min_le_of_le le_rfl
    My.Nat.add_left_mono s.start h
  {
    inner := s.inner,
    start := actual_start,
    stop := actual_stop,
    lawful_start,
    lawful_stop,
  }

private def digits : ByteSlice :=
  ofByteArray ⟨#[0, 1, 2, 3, 4, 5]⟩

#guard digits.slice.toByteArray == ⟨#[0, 1, 2, 3, 4, 5]⟩
#guard (digits.slice (start := 2)).toByteArray == ⟨#[2, 3, 4, 5]⟩
#guard (digits.slice (stop := 2)).toByteArray == ⟨#[0, 1]⟩
#guard (digits.slice 2 5).toByteArray == ⟨#[2, 3, 4]⟩
#guard (digits.slice 2 3).toByteArray == ⟨#[2]⟩
#guard (digits.slice 2 2).toByteArray == ⟨#[]⟩
#guard (digits.slice 2 100).toByteArray == ⟨#[2, 3, 4, 5]⟩
#guard (digits.slice 6 100).toByteArray == ⟨#[]⟩
#guard (digits.slice 50 100).toByteArray == ⟨#[]⟩
#guard (digits.slice 4 2).toByteArray == ⟨#[]⟩
#guard (empty.slice 1 2).toByteArray == ⟨#[]⟩

#guard ((digits.slice 1 5).slice 1 3).toByteArray == ⟨#[2, 3]⟩
#guard ((digits.slice 1 5).slice (start := 1)).toByteArray == ⟨#[2, 3, 4]⟩
#guard ((digits.slice 1 5).slice 0 100).toByteArray == ⟨#[1, 2, 3, 4]⟩
#guard ((digits.slice 1 5).slice 4 100).toByteArray == ⟨#[]⟩
#guard ((digits.slice 1 5).slice 3 1).toByteArray == ⟨#[]⟩

#guard (digits.slice 2 5).size == 3
#guard (digits.slice 2 100).size == 4
#guard (digits.slice 4 2).size == 0

def take (n : Nat) (s : ByteSlice) : ByteSlice :=
  s.slice 0 n

def drop (n : Nat) (s : ByteSlice) : ByteSlice :=
  s.slice n

def popFront (s : ByteSlice) : ByteSlice :=
  s.drop 1

def pop (s : ByteSlice) : ByteSlice :=
  s.take (s.size - 1)

def front? (s : ByteSlice) : Option UInt8 :=
  if ok : 0 < s.size then
    .some (s[0]'ok)
  else
    .none

def back? (s : ByteSlice) : Option UInt8 :=
  if non_empty : s.size ≠ 0 then
    .some (s[s.size.pred]'(My.Nat.pred_lt non_empty))
  else
    .none

-- COWARD front?_eq_getElem?
theorem front?_eq_getElem? (s : ByteSlice) : s.front? = s[0]? :=
  sorry

-- COWARD front?_isSome
theorem front?_isSome (s : ByteSlice) : s.front?.isSome ↔ s.size ≠ 0 :=
  sorry

-- COWARD back?_eq_getElem?
theorem back?_eq_getElem? (s : ByteSlice) : s.back? = s[s.size - 1]? :=
  sorry

-- COWARD back?_isSome
theorem back?_isSome (s : ByteSlice) : s.back?.isSome ↔ s.size ≠ 0 :=
  sorry

theorem slice_stop_def (start stop : Nat) (s : ByteSlice) :
    (s.slice start stop).stop = s.start + min stop s.size :=
  rfl

theorem slice_start_def (start stop : Nat) (s : ByteSlice) :
    (s.slice start stop).start = s.start + min start (min stop s.size) :=
  rfl

private theorem step (start stop : Nat) (s : ByteSlice) :
    (s.slice start stop).size = min stop s.size - min start (min stop s.size) := by
  show
    (s.slice start stop).stop - (s.slice start stop).start =
      min stop s.size - min start (min stop s.size)
  rw [slice_stop_def start stop s]
  rw [slice_start_def start stop s]
  let a := min stop s.size
  show (s.start + a) - (s.start + min start a) = a - min start a
  rw [My.Nat.add_sub_add_left a s.start (min start a)]

theorem size_slice (start stop : Nat) (s : ByteSlice) :
    (s.slice start stop).size = (min stop s.size) - start := by
  rw [step start stop s]
  let a := min stop s.size
  show a - min start a = a - start
  match le_total a start with
  | Or.inl h =>
    have h' : (min start a) = a := min_eq_right h
    rw [h']
    rw [My.Nat.sub_eq_zero_of_le h]
    exact My.Nat.sub_self a
  | Or.inr h =>
    have h' : (min start a) = start := min_eq_left h
    rw [h']

-- COWARD toByteArray_slice
theorem toByteArray_slice (start stop : Nat) (s : ByteSlice) :
    (s.slice start stop).toByteArray = s.toByteArray.extract start stop := by sorry

-- COWARD slice_slice

-- COWARD size_take
theorem size_take (n : Nat) (s : ByteSlice) : (s.take n).size = min n s.size :=
  sorry

-- COWARD size_drop
theorem size_drop (n : Nat) (s : ByteSlice) : (s.drop n).size = s.size - n :=
  sorry

-- COWARD size_pop_lt
theorem size_pop_lt (s : ByteSlice) (h : s.size ≠ 0) : s.pop.size < s.size :=
  sorry

-- COWARD size_pop_lt
theorem size_pop_front_lt (s : ByteSlice) (h : s.size ≠ 0) : s.popFront.size < s.size :=
  sorry

-- COWARD foldl

-- COWARD foldr

-- repeats `foldl`
-- COWARD ForIn
instance [Monad m] : ForIn m ByteSlice UInt8 where
  forIn _ _ _ := sorry

-- repeats `ForIn`
-- COWARD Iterator

-- COWARD any

-- COWARD all

-- COWARD contains

-- COWARD count

-- COWARD find?

-- COWARD findIdx?
partial def findIdx? (pred : UInt8 → Bool) (s : ByteSlice) : Option Nat :=
  go s 0
where go s acc :=
  match s.front? with
  | .some b => if pred b then .some acc else go s.popFront acc.succ
  | .none => .none

def takeWhile (pred : UInt8 → Bool) (s : ByteSlice) : ByteSlice :=
  let n := s.findIdx? (Combinator.not pred) |>.getD s.size
  s.take n

#guard (digits.takeWhile (· ≤ 10)).toByteArray == ⟨#[0, 1, 2, 3, 4, 5]⟩
#guard (digits.takeWhile (· == 0)).toByteArray == ⟨#[0]⟩
#guard (digits.takeWhile (· == 67)).toByteArray == ⟨#[]⟩

def dropWhile (pred : UInt8 → Bool) (s : ByteSlice) : ByteSlice :=
  let n := s.findIdx? (Combinator.not pred) |>.getD s.size
  s.drop n

#guard (digits.dropWhile (· == 67)).toByteArray == ⟨#[0, 1, 2, 3, 4, 5]⟩
#guard (digits.dropWhile (· == 0)).toByteArray == ⟨#[1, 2, 3, 4, 5]⟩
#guard (digits.dropWhile (· ≤ 67)).toByteArray == ⟨#[]⟩

-- a BackwardPattern could replace the predicate someday
-- COWARD dropEndWhile
partial def dropEndWhile (pred : UInt8 → Bool) (s : ByteSlice) : ByteSlice :=
  match s.back? with
  | .some b => if pred b then s.pop.dropEndWhile pred else s
  | .none => s
  -- termination_by s.size
  -- decreasing_by sorry

-- COWARD coTraverse

-- COWARD startsWith

-- COWARD endsWith

-- COWARD split

-- COWARD map

-- COWARD filter

-- COWARD reverse

-- COWARD toList

instance : Inhabited ByteSlice where
  default := empty

instance : EmptyCollection ByteSlice where
  emptyCollection := empty

-- COWARD Ord
instance instOrdByteSlice : Ord ByteSlice where
  compare _ _ := sorry

instance : BEq ByteSlice := Ord.toBEq instOrdByteSlice

-- COWARD EquivBEq
instance : EquivBEq ByteSlice where
  symm := sorry
  trans := sorry
  rfl := sorry

-- repeats the `Hashable` of `ByteArray`
-- COWARD Hashable
instance : Hashable ByteSlice where
  hash _ := sorry

-- COWARD LawfulHashable
instance : LawfulHashable ByteSlice where
  hash_eq := sorry

instance : LE ByteSlice := Ord.toLE instOrdByteSlice

instance : LT ByteSlice := Ord.toLT instOrdByteSlice

-- COWARD Preorder
instance : Preorder ByteSlice where
  le_refl := sorry
  le_trans := sorry
  lt_iff_le_not_ge := sorry

-- repeats `ByteArray` and its `LinearOrder`
-- COWARD Quotient by ==

-- COWARD Repr
instance : Repr ByteSlice where
  reprPrec _ _ := sorry

-- COWARD s[a...b]
instance : Std.Rco.Sliceable ByteSlice Nat ByteSlice where
  mkSlice _ _ := sorry

-- COWARD s[a...*]
instance : Std.Rci.Sliceable ByteSlice Nat ByteSlice where
  mkSlice _ _ := sorry

-- COWARD s[*...b]
instance : Std.Rio.Sliceable ByteSlice Nat ByteSlice where
  mkSlice _ _ := sorry

end ByteSlice

end My
