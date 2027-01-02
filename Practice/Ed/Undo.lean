module

abbrev Buffer := List String

def buffer : Buffer := ["a", "b", "c", "d"]

inductive Edit
  | delete (pos nLines : Nat)
  | insert (pos : Nat) (lines : List String)
  deriving BEq

def Edit.noOp : Edit := .delete 0 0

def Edit.applyDelete (pos n : Nat) (buffer : Buffer) : Edit × Buffer :=
  sorry

def Edit.applyInsert (pos : Nat) (lines : List String) (buffer : Buffer) : Edit × Buffer :=
  sorry

def Edit.apply (edit : Edit) (buffer : Buffer) : Edit × Buffer :=
  match edit with
  | .delete pos n => applyDelete pos n buffer
  | .insert pos lines => applyInsert pos lines buffer

#guard Edit.noOp.apply buffer == (Edit.noOp, buffer)
#guard Edit.delete 0 1 |>.apply buffer == (Edit.insert 0 "a", ["b", "c", "d"])
#guard Edit.insert 0 "x" |>.apply buffer ==  (Edit.delete 0 1, ["x", "a", "b", "c", "d"])
