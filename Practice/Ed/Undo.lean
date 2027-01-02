module

abbrev Buffer := List String

def buffer : Buffer := ["a", "b", "c", "d"]

inductive Edit
  | delete (pos nLines : Nat)
  | insert (pos : Nat) (lines : List String)
  deriving BEq

def Edit.isNoOp (edit : Edit) (buffer : Buffer) : Bool :=
  match edit with
  | .delete pos n => n == 0 || pos ≥ buffer.length
  | .insert pos lines => lines.length == 0 || pos ≥ buffer.length

def Edit.applyDelete (pos n : Nat) (buffer : Buffer) : Edit × Buffer :=
  let (head, rest) := buffer.splitAt pos
  let (deleted, tail) := rest.splitAt n
  (.insert pos deleted, head ++ tail)

def Edit.applyInsert (pos : Nat) (lines : List String) (buffer : Buffer) : Edit × Buffer :=
  let (head, tail) := buffer.splitAt pos
  (.delete pos lines.length, head ++ lines ++ tail)

def Edit.apply (edit : Edit) (buffer : Buffer) : Edit × Buffer :=
  match edit with
  | .delete pos n => applyDelete pos n buffer
  | .insert pos lines => applyInsert pos lines buffer

-- no-ops are no-ops
#guard Edit.delete 0 0 |>.isNoOp buffer
#guard Edit.delete 4 0 |>.isNoOp buffer
#guard Edit.insert 0 [] |>.isNoOp buffer
#guard Edit.insert 4 ["67"] |>.isNoOp buffer

-- no-ops do nothing
#guard (Edit.delete 0 0 |>.apply buffer |>.snd) == buffer
#guard (Edit.delete 4 0 |>.apply buffer |>.snd) == buffer
#guard (Edit.insert 0 [] |>.apply buffer |>.snd) == buffer
#guard (Edit.insert 4 ["67"] |>.apply buffer |>.snd) == buffer

-- no-ops dual is also a no-op
#guard Edit.delete 0 0 |>.apply buffer |>.fst |>.isNoOp buffer
#guard Edit.delete 4 0 |>.apply buffer |>.fst |>.isNoOp buffer
#guard Edit.insert 0 [] |>.apply buffer |>.fst |>.isNoOp buffer
#guard Edit.insert 4 ["67"] |>.apply buffer |>.fst |>.isNoOp buffer

#guard (Edit.delete 0 1 |>.apply buffer) == (Edit.insert 0 "a", ["b", "c", "d"])
#guard (Edit.insert 0 "x" |>.apply buffer) == (Edit.delete 0 1, ["x", "a", "b", "c", "d"])
