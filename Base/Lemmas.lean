module

theorem My.lt_add_one (n : Nat) : n < n + 1 := Nat.le_refl (n + 1)

example (n size : Nat) (h : size = n + 1) : n < size := by
  rw [h]
  exact My.lt_add_one n

theorem My.Nat.pred_le : i - 1 ≤ i :=
  match i with
  | 0 => Nat.le_refl 0
  | n + 1 => Nat.le.step (Nat.le_refl n)

example (i size : Nat) (h : i < size) : i - 1 < size :=
  Nat.le_trans (Nat.succ_le_succ My.Nat.pred_le) h

example : ¬∀ n : Nat, n - 1 < n := λ h => Nat.lt_irrefl 0 (h 0)

example (n size : Nat) (h : n < size) : min n size < size := sorry

example (start stop : Nat) : start + (stop - start) = stop := sorry

example (i start stop : Nat) (h : i < stop - start) : start + i < stop := sorry
