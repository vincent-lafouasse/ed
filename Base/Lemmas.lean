module

theorem My.Nat.lt_add_one (n : Nat) : n < n + 1 := Nat.le_refl (n + 1)

example (n size : Nat) (h : size = n + 1) : n < size := by
  rw [h]
  exact My.Nat.lt_add_one n

theorem My.Nat.pred_le (i : Nat) : i - 1 ≤ i :=
  match i with
  | 0 => Nat.le_refl 0
  | n + 1 => Nat.le.step (Nat.le_refl n)

example {i size : Nat} (h : i < size) : i - 1 < size :=
  have h' := Nat.succ_le_succ (My.Nat.pred_le i)
  Nat.le_trans h' h

example : ¬∀ n : Nat, n - 1 < n := λ h => Nat.lt_irrefl 0 (h 0)

theorem My.Nat.pred_lt_of_ne {i n : Nat} (h : n ≠ 0) : i - 1 < i := by
 -- yeah yeah i'll get to it, it's next
 -- might do (pred_le : i - 1 < i) ∧ (i - 1 ≠ i), i'll see
  sorry

theorem My.Nat.le_of_lt {a b : Nat} (h : a < b) : a ≤ b :=
  have h' := Nat.le.step (Nat.le_refl a)
  Nat.le_trans h' h

example {n size : Nat} (h : n < size) : min n size < size := by
  show ite (n ≤ size) n size < size -- alternatively, rw [Nat.min_def]
  rw [ite_eq_left (My.Nat.le_of_lt h)]
  exact h

example (start stop : Nat) : start + (stop - start) = stop := sorry

example (i start stop : Nat) (h : i < stop - start) : start + i < stop := sorry
