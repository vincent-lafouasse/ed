module

import Base.Nat

abbrev Buffer := List String

def buffer : Buffer := ["a", "b", "c", "d"]

inductive Edit
  | delete (pos nLines : Nat)
  | insert (pos : Nat) (lines : List String)
  deriving BEq, Repr

def Edit.isNoOp (edit : Edit) (buffer : Buffer) : Bool :=
  match edit with
  | .delete pos n => n == 0 || pos ≥ buffer.length
  | .insert _pos lines => lines.length == 0

def Edit.applyDelete (pos n : Nat) (buffer : Buffer) : Edit × Buffer :=
  let (head, rest) := buffer.splitAt pos
  let (deleted, tail) := rest.splitAt n
  (.insert pos deleted, head ++ tail)

def Edit.applyInsert (pos : Nat) (lines : List String) (buffer : Buffer) : Edit × Buffer :=
  let pos := min pos buffer.length
  let (head, tail) := buffer.splitAt pos
  (.delete pos lines.length, head ++ lines ++ tail)

def Edit.apply (edit : Edit) (buffer : Buffer) : Edit × Buffer :=
  match edit with
  | .delete pos n => applyDelete pos n buffer
  | .insert pos lines => applyInsert pos lines buffer

theorem Edit.dual_of_delete_is_insert {pos n buffer} :
    (applyDelete pos n buffer).fst = .insert pos (buffer.drop pos |>.take n) := by
  unfold applyDelete
  dsimp only
  repeat rw [List.splitAt_eq]

theorem Edit.dual_of_insert_is_delete {pos lines buffer} :
    (applyInsert pos lines buffer).fst = .delete (min pos buffer.length) lines.length := by
  unfold applyInsert
  dsimp only

theorem List.length_splitAt_fst {α} (pos : Nat) (l : List α) (h : pos ≤ l.length) : (l.splitAt pos).fst.length = pos := by
  rw [splitAt_eq]
  rw [length_take]
  exact Nat.min_eq_left h

theorem List.splitAt_fst_of_length_le {α} (pos : Nat) (l : List α) (h : l.length ≤ pos) : (l.splitAt pos).fst = l := by
  rw [splitAt_eq]
  rw [take_of_length_le h]

theorem List.length_splitAt_snd {α} (pos : Nat) (l : List α) : (l.splitAt pos).snd.length = l.length - pos := by
  rw [splitAt_eq]
  rw [← @length_drop]

theorem List.splitAt_append {α} (head tail : List α) :
    List.splitAt head.length (head ++ tail) = (head, tail) := by
  rw [splitAt_eq]
  rw [take_append_length]
  rw [drop_append_length]

theorem List.append_splitAt {α} (pos : Nat) (l : List α) :
    (List.splitAt pos l).fst ++ (List.splitAt pos l).snd = l := by
  rw [List.splitAt_eq]
  rw [List.take_append_drop]

theorem Edit.applyDelete_middle {head middle tail} :
    (applyDelete head.length middle.length (head ++ middle ++ tail)).snd = head ++ tail := by
  unfold applyDelete; dsimp only
  rw [List.append_assoc]
  rw [List.splitAt_append head (middle ++ tail)]
  rw [List.splitAt_append middle tail]

theorem Edit.dual_of_delete_restores_buffer {pos n buffer} :
    let (dual, newBuffer) := applyDelete pos n buffer
    dual.apply newBuffer |>.snd = buffer
    := by
  unfold applyDelete; dsimp only
  unfold apply; dsimp only
  unfold applyInsert; dsimp only
  -- first cut
  generalize seam_def : (min pos (List.length buffer)) = seam
  generalize head_def : (List.splitAt seam buffer).fst = head
  generalize rest_def : (List.splitAt seam buffer).snd = rest
  have h_head_rest : head ++ rest = buffer := by
    rw [← head_def]
    rw [← rest_def]
    exact List.append_splitAt seam buffer
  have head_len : head.length = seam := by
    rw [← head_def]
    apply List.length_splitAt_fst seam buffer
    rw [← seam_def]
    exact Nat.min_le_right pos (List.length buffer)
  have head_rest_len : head.length + rest.length = buffer.length := by
    have : (head ++ rest).length = buffer.length := congrArg List.length h_head_rest
    refine Eq.trans ?_ this
    exact Eq.symm List.length_append
  have rest_len : rest.length = buffer.length - seam := by
    rw [← rest_def]
    exact List.length_splitAt_snd seam buffer
  -- second cut
  generalize nDeleted_def : (min n (buffer.length - seam)) = nDeleted
  generalize middle_def : (List.splitAt nDeleted rest).fst = middle
  generalize tail_def : (List.splitAt nDeleted rest).snd = tail
  have middle_len : middle.length = nDeleted := by
    rw [← middle_def]
    apply List.length_splitAt_fst nDeleted rest
    rw [rest_len]
    rw [← nDeleted_def]
    exact Nat.min_le_right n (List.length buffer - seam)
  have tail_len : (buffer.length - seam) - nDeleted = tail.length := by
    rw [← tail_def]
    rw [List.length_splitAt_snd nDeleted rest]
    rw [rest_len]
  have h_middle_tail : middle ++ tail = rest := by
    rw [← middle_def, ← tail_def]
    exact List.append_splitAt nDeleted rest
  have middle_tail_len : middle.length + tail.length = rest.length := by
    have : (middle ++ tail).length = rest.length := congrArg List.length h_middle_tail
    refine Eq.trans ?_ this
    exact Eq.symm List.length_append
  have h_buffer : head ++ middle ++ tail = buffer := by
    rw [← h_middle_tail] at h_head_rest
    rw [List.append_assoc]
    exact h_head_rest
  have total_len : head.length + middle.length + tail.length = buffer.length := by
    rw [Nat.add_assoc]
    rw [middle_tail_len]
    exact head_rest_len
  have head_tail_len : (head ++ tail).length = buffer.length  - nDeleted := by
    have : (head ++ tail).length = head.length + tail.length := List.length_append
    rw [this]; clear this
    rw [← middle_len]
    rw [Nat.add_assoc, Nat.add_comm middle.length tail.length, ← Nat.add_assoc] at total_len
    exact Nat.sub_eq_of_eq_add total_len.symm |>.symm
  have h_append_len : (min pos (head ++ tail).length) = head.length := by
    rw [head_tail_len]
    rw [← middle_len]
    rw [← total_len]
    sorry
  have h_head_tail := List.splitAt_append head tail
  have : (List.splitAt pos buffer).fst = head := sorry
  rw [this]
  have : (List.splitAt pos buffer).snd = rest := sorry
  rw [this]
  have : (List.splitAt n rest).fst = middle := sorry
  rw [this]
  have : (List.splitAt n rest).snd = tail := sorry
  rw [this]
  rw [h_append_len]
  have : (List.splitAt head.length (head ++ tail)).fst = head := sorry
  rw [this]
  have : (List.splitAt head.length (head ++ tail)).snd = tail := sorry
  rw [this]
  exact h_buffer


theorem Edit.dual_of_insert_restores_buffer {pos lines buffer} :
    let (dual, newBuffer) := applyInsert pos lines buffer
    dual.apply newBuffer |>.snd = buffer
    := by
  unfold applyInsert; dsimp only
  generalize seam_def : (min pos (List.length buffer)) = seam
  generalize head_def : (List.splitAt seam buffer).fst = head
  generalize tail_def : (List.splitAt seam buffer).snd = tail
  have head_length : head.length = seam := by
    rw [← head_def]
    apply List.length_splitAt_fst seam buffer
    rw [← seam_def]
    exact Nat.min_le_right pos (List.length buffer)
  have h_del : (applyDelete seam lines.length (head ++ lines ++ tail)).snd = head ++ tail := by
    rw [← head_length]
    exact applyDelete_middle
  have h_append : head ++ tail = buffer := by
    rw [← head_def, ← tail_def]
    exact List.append_splitAt seam buffer
  exact Eq.trans h_del h_append

-- no-ops are no-ops
#guard Edit.delete 0 0 |>.isNoOp buffer
#guard Edit.delete 4 0 |>.isNoOp buffer
#guard Edit.delete 4 2 |>.isNoOp buffer
#guard Edit.insert 0 [] |>.isNoOp buffer

-- no-ops do nothing
#guard (Edit.delete 0 0 |>.apply buffer |>.snd) == buffer
#guard (Edit.delete 4 0 |>.apply buffer |>.snd) == buffer
#guard (Edit.delete 4 2 |>.apply buffer |>.snd) == buffer
#guard (Edit.insert 0 [] |>.apply buffer |>.snd) == buffer

-- no-op dual is also a no-op
#guard Edit.delete 0 0 |>.apply buffer |>.fst |>.isNoOp buffer
#guard Edit.delete 4 0 |>.apply buffer |>.fst |>.isNoOp buffer
#guard Edit.insert 0 [] |>.apply buffer |>.fst |>.isNoOp buffer

#guard (Edit.delete 0 1 |>.apply buffer) == (Edit.insert 0 ["a"], ["b", "c", "d"])
#guard (Edit.delete 0 2 |>.apply buffer) == (Edit.insert 0 ["a", "b"], ["c", "d"])
#guard (Edit.delete 0 4 |>.apply buffer) == (Edit.insert 0 buffer, [])
#guard (Edit.delete 0 5 |>.apply buffer) == (Edit.insert 0 buffer, [])

#guard (Edit.delete 2 1 |>.apply buffer) == (Edit.insert 2 ["c"], ["a", "b", "d"])
#guard (Edit.delete 2 2 |>.apply buffer) == (Edit.insert 2 ["c", "d"], ["a", "b"])
#guard (Edit.delete 2 3 |>.apply buffer) == (Edit.insert 2 ["c", "d"], ["a", "b"])
#guard (Edit.delete 2 4 |>.apply buffer) == (Edit.insert 2 ["c", "d"], ["a", "b"])

#guard (Edit.insert 0 ["x"] |>.apply buffer) == (Edit.delete 0 1, ["x", "a", "b", "c", "d"])
#guard (Edit.insert 0 ["x", "y"] |>.apply buffer) == (Edit.delete 0 2, ["x", "y", "a", "b", "c", "d"])
#guard (Edit.insert 2 ["x"] |>.apply buffer) == (Edit.delete 2 1, ["a", "b", "x", "c", "d"])
#guard (Edit.insert 2 ["x", "y"] |>.apply buffer) == (Edit.delete 2 2, ["a", "b", "x", "y", "c", "d"])
#guard (Edit.insert 67 ["x"] |>.apply buffer) == (Edit.delete 4 1, ["a", "b", "c", "d", "x"])
#guard (Edit.insert 67 ["x", "y"] |>.apply buffer) == (Edit.delete 4 2, ["a", "b", "c", "d", "x", "y"])
