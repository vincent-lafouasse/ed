module

public import Ed.Command
public import Ed.Config

public structure State where
  buffer : Array ByteArray
  file : Option IO.FS.Handle
  prompt : String
  context : Address.Context
  silent : Bool
  isTerminal : Bool
  exitStatus : UInt32

public def State.fromConfig (cfg : Config) : IO State := do
  let (buffer, file) ←
    match cfg.file with
    | .none => pure (#[], none)
    | .some _path => throw (IO.userError "!!! FIXME: OPENING A FILE IS NOT IMPLEMENTED !!!")
  pure {
    buffer
    file
    prompt := cfg.prompt.getD ""
    context := {
      currentLine := buffer.size -- lines indexing is 1 based
      lastLine := buffer.size
    }
    silent := cfg.silent
    isTerminal := ← (← IO.getStdin).isTty
    exitStatus := 0
  }
