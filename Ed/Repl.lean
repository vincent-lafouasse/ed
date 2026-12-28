module

import Base.Extension.Ascii

import Ed.Command
import Ed.Execution
import Ed.IO
public import Ed.State

public partial def Repl.run (state : State) : IO UInt32 := do
  IO.print state.prompt
  (← IO.getStdout).flush
  let line ← Input.readlineBytes (← IO.getStdin)
  let trim := My.ByteSlice.dropEndWhile UInt8.isWhitespace
  let some line := line.map trim |>.get? | return state.exitStatus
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
