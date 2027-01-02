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

theorem Edit.dual_of_delete_restores_buffer {pos n buffer} :
    let (dual, newBuffer) := applyDelete pos n buffer
    dual.apply newBuffer |>.snd = buffer
    :=
  sorry

theorem List.split_joined {α} (head tail : List α) : List.splitAt head.length (head ++ tail) = (head, tail) := by
  rw [splitAt_eq]
  rw [take_append_length]
  rw [drop_append_length]

theorem Edit.dual_of_insert_restores_buffer {pos lines buffer} :
    let (dual, newBuffer) := applyInsert pos lines buffer
    dual.apply newBuffer |>.snd = buffer
    := by
  unfold applyInsert; dsimp only
  generalize seam_def : (min pos (List.length buffer)) = seam
  generalize head_def : (List.splitAt seam buffer).fst = head
  generalize tail_def : (List.splitAt seam buffer).snd = tail
  have head_length : seam = head.length := by
    rw [← head_def]
    simp only [List.splitAt_eq, List.length_take]
    have : seam ≤ buffer.length := by
      rw [← seam_def]
      exact Nat.min_le_right pos (List.length buffer)
    rw [Nat.min_eq_left this]
  have take_head : List.take seam (head ++ lines ++ tail) = head := by
    rw [← head_def, ← seam_def]
    simp only [List.splitAt_eq, List.append_assoc, List.length_take, Nat.min_assoc, Std.le_refl,
      Nat.min_eq_left, List.take_left']
  have drop_head : List.drop seam (head ++ lines ++ tail) = lines ++ tail := by
    rw [head_length]
    rw [List.append_assoc]
    exact List.drop_left
  have h_del : (applyDelete seam lines.length (head ++ lines ++ tail)).snd = head ++ tail := by
    unfold applyDelete; dsimp only
    repeat rw [List.splitAt_eq]
    rw [take_head]
    congr
    rw [drop_head]
    exact List.drop_left
  have h_append : head ++ tail = buffer := by
    rw [← head_def, ← tail_def]
    rw [List.splitAt_eq]
    rw [@List.take_append_drop]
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
