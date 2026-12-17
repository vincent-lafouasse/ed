module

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
  outfile : Option IO.FS.Handle
  prompt : String
  currentLine : Nat
  terse : Bool
  silent : Bool

def repl_readline : IO (Option String.Slice) :=
  let opt_of_nonempty := λ str => if String.isEmpty str then none else some str
  let trim := (String.dropEndWhile · Char.isWhitespace)
  ((IO.getStdin >>= IO.FS.Stream.getLine) <&> opt_of_nonempty) <&> Option.map trim

partial def repl (state : State) : IO Unit := do
  IO.print state.prompt
  (← IO.getStdout).flush
  let some input ← repl_readline | return
  match Command.parse input with
  | some .quit =>
    pure ()
  | some (.print _range) =>
    IO.println "oops, unimplemented"
    repl state
  | none =>
    let msg := if state.terse then "?" else s!"invalid: `{input}`"
    IO.println msg
    repl state

def State.from_config (cfg : Config) : IO State := do
  let buffer : Array String ←
    match cfg.infile with
    | .some infile =>
      IO.FS.lines infile
    | .none =>
      pure #[]
  let open_outfile := flip IO.FS.Handle.mk IO.FS.Mode.write
  let outfile ← cfg.infile |> Option.mapM open_outfile
  pure {
        buffer
        outfile
        prompt := cfg.prompt.getD "*"
        currentLine := buffer.size -- lines indexing is 1 based
        terse := false
        silent := cfg.silent }

public def entry (args : List String) : IO Unit := do
  let cfg ← Config.parse args |> IO.ofExcept
  let state ← State.from_config cfg
  repl state
