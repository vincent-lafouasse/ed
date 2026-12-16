inductive Command where
  | quit

def parse (input : String.Slice) : Option Command :=
  if input == "q" then some .quit else none


partial def repl (lines : Array String) : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  stdout.putStr "> "
  let input := (← stdin.getLine).dropEndWhile Char.isWhitespace
  stdout.putStrLn s!"\"{input}\""
  match parse input with
  | some .quit => pure ()
  | none =>
    stdout.putStrLn "?"
    repl lines

def main : IO Unit := do
  let lines ← IO.FS.lines "Main.lean"
  repl lines
