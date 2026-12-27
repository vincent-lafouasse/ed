module

public import Base.Order

/-!
Order and subtraction on `Nat`.

For practice. Core has nearly all of it, and `omega` would do the rest.
-/

@[expose] public section

namespace My.Nat

instance : LinearOrder Nat where
  le := Nat.le
  le_refl := @Nat.le_refl
  le_trans := @Nat.le_trans
  le_antisymm := @Nat.le_antisymm
  le_total := @Nat.le_total
  lt := Nat.lt
  lt_iff_le_not_ge := @Nat.lt_iff_le_and_not_ge
  toDecidableLE := inferInstance
  toDecidableEq := inferInstance
  toDecidableLT := inferInstance
  -- all default implementations
  min_def _ _ := rfl
  max_def _ _ := rfl
  compare_eq_compareOfLessAndEq _ _ := rfl

-- core axioms ------------------------------------------

theorem succ_le_succ {a b : Nat} (h : a ≤ b) : a + 1 ≤ b + 1 :=
  _root_.Nat.succ_le_succ h

theorem pred_le_pred {a b : Nat} (h : a ≤ b) : a - 1 ≤ b - 1 :=
  _root_.Nat.pred_le_pred h

theorem le_of_succ_le_succ {a b : Nat} (h : a + 1 ≤ b + 1) : a ≤ b :=
  pred_le_pred h

theorem succ_le_succ_iff_le {a b : Nat} : a + 1 ≤ b + 1 ↔ a ≤ b :=
  Iff.intro le_of_succ_le_succ succ_le_succ

-- XXX use show on all LT proofs to really expose what i'm doing instead of just plainly invoking the LE versions
theorem succ_lt_succ {a b : Nat} (h : a < b) : a + 1 < b + 1 :=
  succ_le_succ h

theorem lt_of_succ_lt_succ {a b : Nat} (h : a + 1 < b + 1) : a < b :=
  le_of_succ_le_succ h

theorem succ_lt_succ_iff_lt {a b : Nat} : a + 1 < b + 1 ↔ a < b :=
  succ_le_succ_iff_le

-- monotonicity -----------------------------------------
-- (N, +) is a commutative ordered monoid

theorem add_right_mono (k : Nat) : Monotone (· + k) := by
  induction k with
  | zero => exact λ _ _ hle => hle
  | succ n ih =>
    intro _ _ hle
    have h := ih hle
    exact succ_le_succ h

theorem add_right_strictMono (k : Nat) : StrictMono (· + k) := by
  induction k with
  | zero => exact λ _ _ hlt => hlt
  | succ n ih =>
    intro _ _ hlt
    have h := ih hlt
    exact succ_le_succ h

theorem add_left_mono (k : Nat) : Monotone (k + ·) := by
  intro a b hle
  show k + a ≤ k + b
  rw [Nat.add_comm k a]
  rw [Nat.add_comm k b]
  exact add_right_mono k hle

theorem add_left_strictMono (k : Nat) : StrictMono (k + ·) := by
  intro _ _ hlt
  exact add_left_mono k hlt

-- cancellation lemmas ----------------------------------
-- (N, +) is a commutative cancel monoid

theorem le_of_add_le_add_right {a b k : Nat} (h : a + k ≤ b + k) : a ≤ b := by
  induction k with
  | zero => exact h
  | succ n ih =>
    rw [← Nat.add_assoc, ← Nat.add_assoc] at h
    rw [succ_le_succ_iff_le] at h
    exact ih h

theorem lt_of_add_lt_add_right {a b k : Nat} (h : a + k < b + k) : a < b := by
  induction k with
  | zero => exact h
  | succ n ih =>
    rw [← Nat.add_assoc, ← Nat.add_assoc] at h
    rw [succ_lt_succ_iff_lt] at h
    exact ih h

theorem le_of_add_le_add_left {a b k : Nat} (h : k + a ≤ k + b) : a ≤ b := by
  rw [Nat.add_comm k a] at h
  rw [Nat.add_comm k b] at h
  exact le_of_add_le_add_right h

theorem lt_of_add_lt_add_left {a b k : Nat} (h : k + a < k + b) : a < b := by
  rw [Nat.add_comm k a] at h
  rw [Nat.add_comm k b] at h
  exact lt_of_add_lt_add_right h

-- XXX consider not taking a b k as implicit since there's no binder
theorem add_le_add_right_iff_le {a b k : Nat} : a + k ≤ b + k ↔ a ≤ b :=
  Iff.intro le_of_add_le_add_right (@add_right_mono k a b)

theorem add_lt_add_right_iff_lt {a b k : Nat} : a + k < b + k ↔ a < b :=
  Iff.intro lt_of_add_lt_add_right (@add_right_strictMono k a b)

theorem add_le_add_left_iff_le {a b k : Nat} : k + a ≤ k + b ↔ a ≤ b := by
  rw [Nat.add_comm k a]
  rw [Nat.add_comm k b]
  exact add_le_add_right_iff_le

theorem add_lt_add_left_iff_lt {a b k : Nat} : k + a < k + b ↔ a < b := by
  rw [Nat.add_comm k a]
  rw [Nat.add_comm k b]
  exact add_lt_add_right_iff_lt

-- one-sided lifting ------------------------------------

theorem lt_succ (n : Nat) : n < n + 1 :=
  le_refl (n + 1)

theorem le_succ (n : Nat) : n ≤ n + 1 :=
  Nat.le.step (le_refl n)

theorem le_succ_of_le {a b : Nat} (h : a ≤ b) : a ≤ b + 1 :=
  le_trans h (le_succ b)

theorem lt_succ_of_lt {a b : Nat} (h : a < b) : a < b + 1 :=
  le_succ_of_le h

theorem lt_of_succ_lt {a b : Nat} (h : a + 1 < b) : a < b :=
  have h : a + 1 < b + 1 := lt_succ_of_lt h
  lt_of_succ_lt_succ h

-- COWARD OrderBot
theorem zero_le (n : Nat) : 0 ≤ n := by
  induction n with
  | zero => exact le_refl 0
  | succ n ih => exact le_trans ih (le_succ n)

-- COWARD OrderBot
theorem eq_zero_of_le_zero {n : Nat} (h : n ≤ 0) : n = 0 :=
  le_antisymm h (zero_le n)

theorem le_add_right (n k : Nat) : n ≤ n + k := by
  induction k with
  | zero => exact le_refl n
  | succ k ih =>
    rw [← Nat.add_assoc]
    exact le_succ_of_le ih

theorem le_add_left (n k : Nat) : n ≤ k + n := by
  rw [Nat.add_comm]
  exact le_add_right n k

theorem le_add_right_of_le {a b k : Nat} (h : a ≤ b) : a ≤ b + k :=
  le_trans h (le_add_right b k)

theorem lt_add_right_of_lt {a b k : Nat} (h : a < b) : a < b + k :=
  le_add_right_of_le h

theorem le_add_left_of_le {a b k : Nat} (h : a ≤ b) : a ≤ k + b := by
  rw [Nat.add_comm]
  exact le_add_right_of_le h

theorem lt_add_left_of_lt {a b k : Nat} (h : a < b) : a < k + b :=
  le_add_left_of_le h

theorem le_of_add_right_le {a b k : Nat} (h : a + k ≤ b) : a ≤ b :=
  le_trans (le_add_right a k) h

-- XXX didn't follow immediately from LE version; can't be bothered rn
theorem lt_of_add_right_lt {a b k : Nat} (h : a + k < b) : a < b :=
  sorry

theorem le_of_add_left_le {a b k : Nat} (h : k + a ≤ b) : a ≤ b := by
  rw [Nat.add_comm k a] at h
  exact le_of_add_right_le h

theorem lt_of_add_left_lt {a b k : Nat} (h : k + a < b) : a < b :=
  le_of_add_left_le h

-- lt and le --------------------------------------------

theorem lt_succ_of_le {a b : Nat} (h : a ≤ b) : a < b + 1 := by
  show a + 1 ≤ b + 1
  exact succ_le_succ h

theorem le_of_lt_succ {a b : Nat} (h : a < b + 1) : a ≤ b := by
  change a + 1 ≤ b + 1 at h
  exact le_of_succ_le_succ h

theorem lt_succ_iff_le {a b : Nat} : a < b + 1 ↔ a ≤ b :=
  Iff.intro le_of_lt_succ lt_succ_of_le

-- pred -------------------------------------------------

theorem pred_le (n : Nat) : n - 1 ≤ n :=
  match n with
  | 0 => le_refl 0
  | k + 1 => le_succ k

theorem not_forall_pred_lt : ¬∀ n : Nat, n - 1 < n := by
  intro h
  exact lt_irrefl 0 (h 0)

theorem pred_le_of_le {a b : Nat} (h : a ≤ b) : a - 1 ≤ b :=
  have h' : a - 1 ≤ a := pred_le a
  le_trans h' h

theorem pred_lt_right_of_lt {a b : Nat} (h : a < b) : a - 1 < b :=
  have h' : (a - 1) + 1 ≤ a + 1 := succ_le_succ (pred_le a)
  le_trans h' h

theorem succ_pred {a : Nat} (h : a ≠ 0) : a - 1 + 1 = a :=
  match a with
  | 0 => by contradiction
  | n + 1 => rfl

theorem exists_succ_of_ne_zero {a : Nat} (h : a ≠ 0) : ∃ (n : Nat), a = n + 1 := by
  exists a - 1
  exact Eq.symm (succ_pred h)

-- order as addition ------------------------------------

theorem zero_lt_succ (a : Nat) : 0 < a + 1 := by
  show 1 ≤ a + 1
  exact le_add_left 1 a

-- COWARD OrderBot
theorem zero_lt_of_ne_zero {a : Nat} (h : a ≠ 0) : 0 < a :=
  match a with
  | 0 => by contradiction
  | n + 1 => zero_lt_succ n

-- COWARD OrderBot
theorem ne_zero_of_zero_lt {a : Nat} (h : 0 < a) : a ≠ 0 := by
  intro hz
  cases a <;> contradiction

-- COWARD OrderBot
theorem ne_zero_iff_zero_lt {a : Nat} : a ≠ 0 ↔ 0 < a :=
  Iff.intro zero_lt_of_ne_zero ne_zero_of_zero_lt

-- COWARD OrderBot
theorem zero_lt_of_lt {a b : Nat} (h : a < b) : 0 < b := by
  show 0 + 1 ≤ b
  exact le_trans (zero_lt_succ a) h

-- COWARD OrderBot
theorem ne_zero_of_lt {a b : Nat} (h : a < b) : b ≠ 0 :=
  ne_zero_of_zero_lt (zero_lt_of_lt h)

theorem pred_lt {a : Nat} (h : a ≠ 0) : a - 1 < a :=
  le_of_eq (succ_pred h)

theorem pred_lt_of_lt {a b : Nat} (h : a < b) : b - 1 < b :=
  pred_lt (ne_zero_of_lt h)

theorem lt_add_right_of_ne_zero {a b : Nat} (hnz : b ≠ 0) : a < a + b :=
  have h : 0 < b := zero_lt_of_ne_zero hnz
  have h : a + 0 < a + b := add_left_strictMono a h
  h

theorem ne_zero_of_lt_add_right {a b : Nat} (hlt : a < a + b) : b ≠ 0 := by
  change a + 0 < a + b at hlt
  rw [@add_lt_add_left_iff_lt 0 b a] at hlt
  exact ne_zero_of_zero_lt hlt

theorem lt_add_right_iff_ne_zero {a b : Nat} : a < a + b ↔ b ≠ 0 :=
  Iff.intro ne_zero_of_lt_add_right lt_add_right_of_ne_zero

theorem lt_add_left_iff_ne_zero {a b : Nat} : a < b + a ↔ b ≠ 0 := by
  rw [Nat.add_comm]
  exact lt_add_right_iff_ne_zero

theorem exists_add_of_le {a b : Nat} (h : a ≤ b) : ∃ (c : Nat), b = a + c := by
  induction a with
  | zero => exact Exists.intro b (Nat.zero_add b).symm
  | succ n ih =>
    change n < b at h -- not necessary this version makes more sense
    obtain ⟨c, hc⟩ := ih (le_of_lt h)
    have hcnz : c ≠ 0 := by
      rw [hc] at h
      exact ne_zero_of_lt_add_right h
    exists c - 1
    rw [hc]
    calc
      n + c
      _ = n + (c - 1 + 1) := by rw [succ_pred hcnz]
      _ = n + 1 + (c - 1) := by ac_rfl

theorem le_iff_exists_add {a b : Nat} : a ≤ b ↔ ∃ (c : Nat), b = a + c :=
  sorry

-- sub --------------------------------------------------

theorem sub_succ (n m : Nat) : n - m.succ = (n - m).pred :=
  rfl

theorem succ_sub_succ (n m : Nat) : n.succ - m.succ = n - m := by
  induction m with
  | zero => rfl -- buncha unfolding
  | succ m ih =>
    rw [sub_succ]
    rw [ih]
    rw [sub_succ]

theorem sub_le (a b : Nat) : a - b ≤ a := by
  induction b with
  | zero => exact le_refl a
  | succ b ih =>
    rw [sub_succ]
    exact le_trans (pred_le (a - b)) ih

theorem sub_right_mono (k : Nat) : Monotone (· - k) := by
  induction k with
  | zero => exact λ _ _ hle => hle
  | succ n ih =>
    intro a b hle
    have h := ih hle
    change a - n ≤ b - n at h
    show a - (n + 1) ≤ b - (n + 1)
    rw [sub_succ, sub_succ]
    exact pred_le_pred h

theorem zero_sub (n : Nat) : 0 - n = 0 :=
  eq_zero_of_le_zero (sub_le 0 n)

theorem add_sub_add_right (n k m : Nat) : n + k - (m + k) = n - m := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [← Nat.add_assoc n k 1]
    rw [← Nat.add_assoc m k 1]
    rw [succ_sub_succ]
    exact ih

theorem add_sub_add_left (n k m : Nat) : k + n - (k + m) = n - m := by
  rw [Nat.add_comm k n]
  rw [Nat.add_comm k m]
  exact add_sub_add_right n k m

theorem add_sub_cancel_left (a b : Nat) : a + b - a = b := by
  show a + b - (a + 0) = b
  rw [add_sub_add_left b a 0]
  rfl

theorem not_forall_add_sub : ¬∀ a b : Nat, a + (b - a) = b := by
  intro h
  have he : 1 = 0 := h 1 0
  contradiction

theorem add_sub_of_le {a b : Nat} (h : a ≤ b) : a + (b - a) = b := by
  obtain ⟨c, rfl⟩ := exists_add_of_le h
  rw [add_sub_cancel_left]

theorem add_sub_assoc {a b c : Nat} (h : c ≤ b) : a + b - c = a + (b - c) := by
  obtain ⟨b, rfl⟩ := exists_add_of_le h
  rw [add_sub_cancel_left c b]
  have h : a + (c + b) - c = c + (a + b) - c := by ac_rfl
  rw [h]
  rw [add_sub_cancel_left c (a + b)]

theorem sub_self (a : Nat) : a - a = 0 :=
  add_sub_cancel_left a 0

theorem succ_sub_self (a : Nat) : a.succ - a = 1 :=
  add_sub_cancel_left a 1

theorem sub_eq_zero_of_le {a b : Nat} (h : a ≤ b) : a - b = 0 := by
  apply eq_zero_of_le_zero
  have h : a - b ≤ b - b := sub_right_mono b h
  rw [sub_self b] at h
  exact h

theorem sub_lt_sub_left {a b k : Nat} (hba : b < a) (hbk : b < k) : k - a < k - b := by
  obtain ⟨a, rfl⟩ := exists_add_of_le hba
  obtain ⟨k, rfl⟩ := exists_add_of_le hbk
  rw [Nat.add_comm b.succ k]
  rw [Nat.add_comm b.succ a]
  rw [add_sub_add_right]
  rw [add_sub_assoc (le_succ b)]
  rw [succ_sub_self b]
  show (k - a) + 1 ≤ k + 1
  exact add_right_mono 1 (sub_le k a)

theorem sub_left_anti (k : Nat) : Antitone (k - ·) :=
  sorry

theorem lt_sub_of_add_lt {a b k : Nat} (h : k + a < b) : a < b - k :=
  sorry

theorem sub_eq_iff_eq_add {a b c : Nat} (h : b ≤ a) : a - b = c ↔ a = c + b :=
  sorry

theorem sub_le_iff_le_add {a b k : Nat} : a - k ≤ b ↔ a ≤ b + k :=
  sorry

theorem add_lt_of_lt_sub {a b k : Nat} (h : a < b - k) : k + a < b :=
  sorry

theorem lt_sub_iff_add_lt {a b k : Nat} : a < b - k ↔ k + a < b :=
  sorry

-- min and max ------------------------------------------

-- COWARD LinearOrder
theorem le_min_iff {a b c : Nat} : c ≤ min a b ↔ c ≤ a ∧ c ≤ b :=
  sorry

-- COWARD LinearOrder
theorem max_le_iff {a b c : Nat} : max a b ≤ c ↔ a ≤ c ∧ b ≤ c :=
  sorry

-- COWARD LinearOrder
theorem min_lt_of_lt {a b : Nat} (h : a < b) : min a b < b := by
  show ite (a ≤ b) a b < b -- alternatively, rw [Nat.min_def] but showing's more explicit
  rw [ite_eq_left (le_of_lt h)]
  exact h

-- examples ---------------------------------------------

example {a b : Nat} (h : a + b = 0) : a = 0 ∧ b = 0 :=
  sorry

example : ¬∀ a b c : Nat, max a c = max b c → a = b :=
  sorry

example (a b : Nat) : min a b + max a b = a + b :=
  sorry

end My.Nat
