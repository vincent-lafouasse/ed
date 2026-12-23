module

import Ed.Command
public import Ed.State

inductive StringOrEof
  | str (s : String.Slice)
  | eof

def StringOrEof.get? (self : StringOrEof) : Option String.Slice :=
  match self with
  | .str s => s
  | .eof => none

def Repl.readline : IO StringOrEof := do
  let stdin ← IO.getStdin
  let raw ← IO.FS.Stream.getLine stdin
  if raw.isEmpty then return .eof
  let trim (raw : String.Slice) := raw.dropEndWhile Char.isWhitespace
  pure (.str (trim raw))

public partial def Repl.run (state : State) : IO Unit := do
  IO.print state.prompt
  (← IO.getStdout).flush
  let some line := (← Repl.readline).get? | return
  match Command.parse state.context line with
  | .ok .quit => pure ()
  | .ok _ | .error (.unimplemented _) | .error (.ofAddrError .unimplementedSearch) =>
    IO.println s!"!!! FIXME: `{line}` IS NOT IMPLEMENTED !!!"
    run state
  | .error _err =>
    IO.println "?"
    run state
