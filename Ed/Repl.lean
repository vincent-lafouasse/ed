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

public partial def Repl.run (state : State) : IO UInt32 := do
  IO.print state.prompt
  (← IO.getStdout).flush
  let some line := (← Repl.readline).get? | return state.exitCode
  match Command.parse state.context line with
  | .ok .quit => pure state.exitCode
  | .ok .terseMode => run { state with terse := !state.terse }
  | .ok _ | .error (.unimplemented _) =>
    IO.println "oops, unimplemented"
    run { state with failed := true }
  | .error _err =>
    let msg := if state.terse then "?" else s!"invalid: `{line}`"
    IO.println msg
    run { state with failed := true }
