module

namespace My.Nat

-- ------------------------------------------------------

def Monotone (f : Nat → Nat) :=
  ∀ ⦃a b : Nat⦄, a ≤ b → f a ≤ f b

def StrictMono (f : Nat → Nat) :=
  ∀ ⦃a b : Nat⦄, a < b → f a < f b

def Antitone (f : Nat → Nat) :=
  ∀ ⦃a b : Nat⦄, a ≤ b → f b ≤ f a

-- (N, +) is a commutative ordered monoid
theorem add_right_mono (k : Nat) : Monotone (· + k) := by
  induction k with
  | zero => exact λ _ _ hle => hle
  | succ n ih =>
    intro _ _ hle
    have h := ih hle
    exact Nat.succ_le_succ h

theorem add_right_strict_mono (k : Nat) : StrictMono (· + k) := by
  induction k with
  | zero => exact λ _ _ hlt => hlt
  | succ n ih =>
    intro _ _ hlt
    have h := ih hlt
    exact Nat.succ_le_succ h

theorem add_left_mono (k : Nat) : Monotone (k + ·) := by
  intro a b hle
  show k + a ≤ k + b
  conv => lhs; rw [Nat.add_comm]
  conv => rhs; rw [Nat.add_comm]
  exact add_right_mono k hle

theorem add_left_strict_mono (k : Nat) : Monotone (k + ·) := by
  intro _ _ hlt
  exact add_left_mono k hlt

theorem le_of_add_le_add_right {n m k : Nat} (h : n + k ≤ m + k) : n ≤ m :=
  sorry

theorem succ_le_succ : ∀ {n m : Nat}, n ≤ m → n.succ ≤ m.succ :=
  @add_right_mono 1

theorem succ_lt_succ : ∀ {n m : Nat}, n < m → n.succ < m.succ :=
  @add_right_strict_mono 1

theorem sub_right_mono (k : Nat) : Monotone (· - k) := by
  induction k with
  | zero => exact λ _ _ hle => hle
  | succ n ih =>
    intro a b hle
    have h := ih hle
    exact Nat.sub_le_sub_right hle (n + 1)

theorem sub_left_anti (k : Nat) : Antitone (k - ·) :=
  sorry

-- ------------------------------------------------------

theorem lt_succ (n : Nat) : n < n + 1 :=
  Nat.le_refl (n + 1)

theorem le_succ (n : Nat) : n ≤ n + 1 :=
  Nat.le.step (Nat.le_refl n)

theorem pred_le (n : Nat) : n - 1 ≤ n :=
  match n with
  | 0 => Nat.le_refl 0
  | k + 1 => le_succ k

theorem no_pred_lt : ¬∀ n : Nat, n - 1 < n := λ h => Nat.lt_irrefl 0 (h 0)

-- ------------------------------------------------------

theorem le_succ_of_le {n m : Nat} (h : n ≤ m) : n ≤ m + 1 :=
  Nat.le_trans h (le_succ m)

theorem lt_succ_of_lt {n m : Nat} (h : n < m) : n < m + 1 :=
  le_succ_of_le h

theorem pred_le_of_le {n m : Nat} (h : n ≤ m) : n - 1 ≤ m :=
  have h' : n - 1 ≤ n := pred_le n
  Nat.le_trans h' h

theorem pred_lt_of_lt {n m : Nat} (h : n < m) : n - 1 < m :=
  have h' : (n - 1) + 1 ≤ n + 1 := succ_le_succ (pred_le n)
  Nat.le_trans h' h

-- ------------------------------------------------------

theorem le_of_lt {a b : Nat} (h : a < b) : a ≤ b :=
  have h' : a ≤ a + 1 := le_succ a
  Nat.le_trans h' h

theorem pred_succ {i : Nat} (h : i ≠ 0) : i - 1 + 1 = i :=
  match i with
  | 0 => by contradiction
  | n + 1 => rfl

theorem succ_of_ne {i : Nat} (h : i ≠ 0) : ∃ n : Nat, i = n + 1 := by
  exists i - 1
  exact Eq.symm (pred_succ h)

example {n size : Nat} (h : n < size) : min n size < size := by
  show ite (n ≤ size) n size < size -- alternatively, rw [Nat.min_def] but showing's more explicit
  rw [ite_eq_left (le_of_lt h)]
  exact h

example : ¬∀ (start stop : Nat), start + (stop - start) = stop := by
  intro h
  have he : 1 = 0 := h 1 0
  contradiction

theorem ne_zero_iff_zero_lt (x : Nat) : x ≠ 0 ↔ 0 < x :=
  sorry

theorem lt_add_right_of_ne_zero {n x : Nat} (hnz : x ≠ 0) : n < n + x := by
  induction n with
  | zero =>
    rw [Nat.zero_add]; exact (ne_zero_iff_zero_lt x).mp hnz
  | succ n ih => sorry

theorem ne_zero_of_lt_add_right {n x : Nat} (hlt : n < n + x) : x ≠ 0 := by sorry

theorem lt_add_right_iff_ne_zero {n x : Nat} : n < n + x ↔ x ≠ 0 :=
  Iff.intro ne_zero_of_lt_add_right lt_add_right_of_ne_zero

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
      _ = n + (c - 1 + 1) := by rw [pred_succ hcnz]
      _ = n + 1 + (c - 1) := by ac_rfl

theorem le_iff_exists_add {a b : Nat} : a ≤ b ↔ ∃ (c : Nat), b = a + c :=
  sorry

theorem add_sub_cancel_left (a c : Nat) : a + c - a = c :=
  sorry

theorem sub_eq_zero_of_le {a b : Nat} (h : a ≤ b) : a - b = 0 :=
  sorry

theorem add_sub_of_le {start stop : Nat} (h : start ≤ stop) : start + (stop - start) = stop :=
  sorry

theorem sub_le_iff_le_add {a b k : Nat} : a - k ≤ b ↔ a ≤ b + k :=
  sorry

theorem add_lt_of_lt_sub {i start stop : Nat} (h : i < stop - start) : start + i < stop :=
  sorry

end My.Nat
