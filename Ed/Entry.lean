module

import Ed.Config

inductive Address where
  | implied
  | current
  | last
  | loc (n : Nat)
  | marked (mark : Char)

inductive Address.ParseError where
  | invalid_mark (mark : Char)

def Address.parse (s : String.Slice) : Except ParseError (Address × String.Slice) := do
  match s.front? with
  | '.' => pure (current, s.drop 1)
  | '$' => pure (last, s.drop 1)
  | _ => pure (implied, s)

def Range := Address × Address

inductive Command where
  | print (range : Range)
  | quit

def Command.parse (input : String.Slice) : Option Command :=
  if input == "q" then some quit else none

partial def repl (lines : Array String) (cfg : Config) : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  stdout.putStr "*"
  stdout.flush
  let input := (← stdin.getLine).dropEndWhile Char.isWhitespace
  match Command.parse input with
  | some .quit => pure ()
  | some (.print _range) =>
    stdout.putStrLn "oops, unimplemented"
    repl lines cfg
  | none =>
    let msg := if cfg.terse then "?" else s!"invalid: `{input}`"
    stdout.putStrLn msg
    repl lines cfg

public def entry (args : List String) : IO Unit := do
  let lines ← IO.FS.lines "Main.lean"
  let cfg := Config.parse args
  repl lines cfg
