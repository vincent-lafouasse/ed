module

import Ed.Config

inductive Address where
  | implied
  | current
  | last
  | loc (n : Nat)
  | marked (mark : Char)

inductive Address.ParseError where
  | invalidMark (mark : Char)
  | absentMark

def Address.parse (s : String.Slice) : Except ParseError (Address × String.Slice) :=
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
  outfile : Option IO.FS.Handle
  prompt : String
  currentLine : Nat
  terse : Bool
  silent : Bool

partial def repl (lines : Array String) (state : State) : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  stdout.putStr "*"
  stdout.flush
  let raw ← stdin.getLine
  if raw.isEmpty then pure () /- eof -/ else
  let input := raw.dropEndWhile Char.isWhitespace
  match Command.parse input with
  | some .quit => pure ()
  | some (.print _range) =>
    stdout.putStrLn "oops, unimplemented"
    repl lines state
  | none =>
    let msg := if state.terse then "?" else s!"invalid: `{input}`"
    stdout.putStrLn msg
    repl lines state

def State.from_config (cfg : Config) : IO State := do
  let buffer : Array String ← match cfg.infile with
    | .some infile => IO.FS.lines infile
    | .none => pure #[]
  let prompt := cfg.prompt.getD "*"
  pure {
    buffer
    outfile := none
    prompt
    currentLine := buffer.size - 1 -- intended saturating sub
    terse := false
    silent := cfg.silent
  }

public def entry (args : List String) : IO Unit := do
  let lines ← IO.FS.lines "Main.lean"
  let cfg ← Config.parse args |> IO.ofExcept
  let state ← State.from_config cfg
  repl lines state
