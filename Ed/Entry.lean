module

import Ed.Config

structure Config where
  terse : Bool

instance : Inhabited Config where
  default := {
    terse := false
    }

def Config.parse (args : List String) : Config :=
  match args with
  | _ => default

inductive Address where
  | current
  | loc (n : Nat)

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
