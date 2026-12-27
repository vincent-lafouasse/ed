module

import Ed.Command
public import Ed.State

inductive BytesOrEof
  | bytes (bytes : My.ByteSlice)
  | eof

def BytesOrEof.get? (self : BytesOrEof) : Option My.ByteSlice :=
  match self with
  | .bytes bs => bs
  | .eof => none

def BytesOrEof.map (self : BytesOrEof) (f : My.ByteSlice → My.ByteSlice) : BytesOrEof  :=
  match self with
  | .bytes bs => .bytes (f bs)
  | .eof => .eof

partial def Input.readlineBytes (stream : IO.FS.Stream) : IO BytesOrEof :=
  go ∅ stream
where go (acc : ByteArray) (stream : IO.FS.Stream) : IO BytesOrEof := do
  let byteSingleton ← stream.read 1
  let acc := acc.append byteSingleton
  match byteSingleton[0]?.map Char.ofUInt8 with
  | some '\n' => pure (.bytes acc)
  | none => pure .eof
  | some _ => go acc stream

def Repl.readline : IO BytesOrEof := do
  let stdin ← IO.getStdin
  let raw ← IO.FS.Stream.getLine stdin
  if raw.isEmpty then return .eof
  let trimmed := raw.dropEndWhile Char.isWhitespace
  let bytes := trimmed.toString.toUTF8
  pure (.bytes bytes)

public partial def Repl.run (state : State) : IO Unit := do
  IO.print state.prompt
  (← IO.getStdout).flush
  let some line := (← Repl.readline).get? | return
  match Command.parse state.context line with
  | .ok .quit => pure ()
  | .ok _ | .error (.unimplemented _) | .error (.ofAddrError .unimplementedSearch) =>
    IO.println s!"!!! FIXME: `{String.fromUTF8Lossy line.toByteArray}` IS NOT IMPLEMENTED !!!"
    run state
  | .error _err =>
    IO.println "?"
    run state
