module

import Base.Bool

import Ed.Config

public inductive Address where
  | implied
  | current
  | last
  | loc (n : Nat)
  | marked (mark : Char)

public inductive Address.ParseError where
  | invalidMark (mark : Char)
  | absentMark

public def Address.parse (s : String.Slice) : Except ParseError (Address × String.Slice) :=
  match s.front?, (s.drop 1).front? with
  | some '.', _ => pure (current, s.drop 1)
  | some '$', _ => pure (last, s.drop 1)
  | some '\'', some c => if c.isLower then pure (marked c, s.drop 2) else throw (.invalidMark c)
  | some '\'', none => throw (.absentMark)
  | _, _ => pure (implied, s)

structure Range where
  fst : Address
  snd : Address

inductive Command where
  | print (range : Range)
  | quit

def Command.parse (input : String.Slice) : Option Command :=
  if input == "q" then some quit else none

structure State where
  buffer : Array String
  file : Option IO.FS.Handle
  prompt : String
  currentLine : Nat
  terse : Bool
  silent : Bool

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

partial def Repl.run (state : State) : IO Unit := do
  IO.print state.prompt
  (← IO.getStdout).flush
  let some line := (← Repl.readline).get? | return
  match Command.parse line with
  | some .quit => pure ()
  | none =>
    let msg := if state.terse then "?" else s!"invalid: `{line}`"
    IO.println msg
    run state
  | _ =>
    IO.println "oops, unimplemented"
    run state

open IO.FS
open System.FilePath
def State.from_config (cfg : Config) : IO State := do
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

public def entry (args : List String) : IO Unit := do
  let cfg ← Config.parse args |> IO.ofExcept
  let state ← State.from_config cfg
  Repl.run state
