module

public import Ed.Config

public structure State where
  buffer : Array String
  file : Option IO.FS.Handle
  prompt : String
  currentLine : Nat
  terse : Bool
  silent : Bool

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
        prompt := cfg.prompt.getD "*"
        currentLine := buffer.size -- lines indexing is 1 based
        terse := false
        silent := cfg.silent }

public structure State.Context where
  currentLine : Nat
  lastLine : Nat
  marks : List (Char × Nat) := []

public def State.context (state : State) : Context :=
  { currentLine := state.currentLine, lastLine := state.buffer.size }
