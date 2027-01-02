module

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
#guard Edit.delete 4 2 |>.apply buffer |>.fst |>.isNoOp buffer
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

-- undoing gives back the original buffer
#guard let (undo, changed) := Edit.delete 0 0 |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.delete 0 1 |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.delete 0 4 |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.delete 0 5 |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.delete 2 1 |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.delete 2 2 |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.delete 2 3 |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.delete 4 2 |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.delete 67 2 |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.insert 0 [] |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.insert 0 ["x"] |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.insert 2 ["x", "y"] |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.insert 4 ["x"] |>.apply buffer; (undo.apply changed).snd == buffer
#guard let (undo, changed) := Edit.insert 67 ["x", "y"] |>.apply buffer; (undo.apply changed).snd == buffer
