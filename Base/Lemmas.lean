module

theorem My.Nat.lt_add_one (n : Nat) : n < n + 1 := Nat.le_refl (n + 1)

example {n size : Nat} (h : size = n + 1) : n < size := by
  rw [h]
  exact My.Nat.lt_add_one n

theorem My.Nat.le_succ (i : Nat) : i ≤ i + 1 :=
  Nat.le.step (Nat.le_refl i)

theorem My.Nat.pred_le (i : Nat) : i - 1 ≤ i :=
  match i with
  | 0 => Nat.le_refl 0
  | n + 1 => le_succ n

example {i size : Nat} (h : i < size) : i - 1 < size :=
  have h' : (i - 1) + 1 ≤ i + 1 := Nat.succ_le_succ (My.Nat.pred_le i)
  Nat.le_trans h' h

example : ¬∀ n : Nat, n - 1 < n := λ h => Nat.lt_irrefl 0 (h 0)

theorem My.Nat.sub_one_add_one {i : Nat} (h : i ≠ 0) : i - 1 + 1 = i :=
  match i with
  | 0 => by contradiction
  | n + 1 => rfl
                                                -- it's unique too obviously
theorem My.Nat.succ_of_ne {i : Nat} (h : i ≠ 0) : ∃ n : Nat, i = n + 1 := by
  exists i - 1
  exact Eq.symm (sub_one_add_one h)

theorem My.Nat.pred_lt_of_ne {i : Nat} (h : i ≠ 0) : i - 1 < i := by
  obtain ⟨n, h⟩ := succ_of_ne h
  subst h
  exact lt_add_one n

theorem My.Nat.le_of_lt {a b : Nat} (h : a < b) : a ≤ b :=
  have h' : a ≤ a + 1 := le_succ a
  Nat.le_trans h' h

example {n size : Nat} (h : n < size) : min n size < size := by
  show ite (n ≤ size) n size < size -- alternatively, rw [Nat.min_def] but showing's more explicit
  rw [ite_eq_left (My.Nat.le_of_lt h)]
  exact h

example : ¬∀ (start stop : Nat), start + (stop - start) = stop := by
  intro h
  have he : 1 = 0 := h 1 0
  contradiction

theorem My.Nat.lt_add_right_of_ne_zero {n x : Nat} (hnz : x ≠ 0) : n < n + x := by
  obtain ⟨y, hsucc⟩ := succ_of_ne hnz
  subst hsucc; clear hnz
  rw [← Nat.add_assoc, Nat.add_right_comm]
  apply Nat.lt_trans (lt_add_one n)
  sorry

theorem My.Nat.ne_zero_of_lt_add_right {n x : Nat} (hlt : n < n + x) : x ≠ 0 := by
  sorry

theorem My.Nat.lt_add_right_iff_ne_zero {n x : Nat} : n < n + x ↔ x ≠ 0 :=
  Iff.intro ne_zero_of_lt_add_right lt_add_right_of_ne_zero

theorem My.Nat.exists_add_of_le {a b : Nat} (h : a ≤ b) : ∃ (c : Nat), b = a + c := by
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
    calc n + c
      _ = n + (c - 1 + 1) := by rw [sub_one_add_one hcnz]
      _ = n + 1 + (c - 1) := by ac_rfl

theorem My.Nat.add_sub_of_le {start stop : Nat} (h : start ≤ stop) :
    start + (stop - start) = stop :=
  sorry

theorem My.Nat.add_lt_of_lt_sub {i start stop : Nat} (h : i < stop - start) : start + i < stop :=
  sorry
