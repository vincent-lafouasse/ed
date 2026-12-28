module

import Ed.Command
import Ed.Execution
public import Ed.State

import Base.Extension.Ascii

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
  | some '\n' => return .bytes acc
  | none => return if acc.isEmpty then .eof else .bytes acc
  | some _ => go acc stream

def Repl.readline : IO BytesOrEof := do
  let stdin ← IO.getStdin
  let line ← Input.readlineBytes stdin
  let trim := My.ByteSlice.dropEndWhile UInt8.isWhitespace
  return line.map trim

public partial def Repl.run (state : State) : IO UInt32 := do
  IO.print state.prompt
  (← IO.getStdout).flush
  let some line := (← Repl.readline).get? | return state.exitStatus
  match Command.parse state.context line with
  | .ok .quit => return state.exitStatus
  | .ok command => run (← command.execute state)
  | .error (.ofAddrError .unimplementedSearch) =>
    IO.println s!"!!! FIXME: `{String.fromUTF8Lossy line.toByteArray}` IS NOT IMPLEMENTED !!!"
    run state
  | .error _err =>
    IO.println "?"
    unless state.isTerminal do return 1
    run { state with exitStatus := 1 }
