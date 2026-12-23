module

public import Ed.Command
public import Ed.Config

public structure State where
  buffer : Array String
  file : Option IO.FS.Handle
  prompt : String
  context : Address.Context
  terse : Bool
  silent : Bool
  failed : Bool

public def State.exitCode (state : State) : UInt32 :=
  if state.failed then 1 else 0

open IO.FS in
open System.FilePath in
public def State.fromConfig (cfg : Config) : IO State := do
  let (buffer, file) ←
    match cfg.file with
    | .none => pure (#[], none)
    | .some path =>
      if (← pathExists path) then
        pure (← IO.FS.lines path, some (← Handle.mk path .readWrite))
      else
        pure (#[], some (← Handle.mk path .writeNew))
  pure {
    buffer
    file
    prompt := cfg.prompt.getD ""
    context := {
      currentLine := buffer.size -- lines indexing is 1 based
      lastLine := buffer.size
    }
    terse := true
    silent := cfg.silent
    failed := false
  }
