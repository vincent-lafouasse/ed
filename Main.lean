partial def repl (lines : Array String) : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  stdout.putStr "> "
  let input := (← stdin.getLine).dropEndWhile Char.isWhitespace
  stdout.putStrLn input.copy
  repl lines

def main : IO Unit := do
  let lines ← IO.FS.lines "Main.lean"
  repl lines
