inductive Address where
  | current
  | loc (n : Nat)

def Range := Address × Address

inductive Command where
  | print (range : Range)
  | quit

def parse (input : String.Slice) : Option Command :=
  if input == "q" then some .quit else none

partial def repl (lines : Array String) : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  stdout.putStr "*"
  let input := (← stdin.getLine).dropEndWhile Char.isWhitespace
  match parse input with
  | some .quit => pure ()
  | some (.print _range) =>
    stdout.putStrLn "oops, unimplemented"
    repl lines
  | none =>
    stdout.putStrLn "?"
    repl lines

def main : IO Unit := do
  let lines ← IO.FS.lines "Main.lean"
  repl lines
