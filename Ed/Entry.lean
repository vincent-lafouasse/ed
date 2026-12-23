module

import Base.Bool
import Base.Option
import Base.String

import Ed.Config

structure State where
  buffer : Array String
  file : Option IO.FS.Handle
  prompt : String
  currentLine : Nat
  terse : Bool
  silent : Bool

open IO.FS in
open System.FilePath in
def State.fromConfig (cfg : Config) : IO State := do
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

inductive SearchDirection where
  | forward
  | backward
  deriving BEq

inductive Address where
  | implied
  | current
  | last
  | absolute (n : Nat)
  | search (dir : SearchDirection) (re : String)
  | offset (base : Address) (n : Int)
  | marked (mark : Char)
  deriving BEq

namespace Address

inductive ParseError where
  | invalidMark (mark : Char)
  | absentMark
  deriving Inhabited

def charToInt (c : Char) : Option Nat :=
  c.isDigit.then (c.toNat - '0'.toNat)

partial def parseInteger (s : String.Slice) : Option (Nat × String.Slice) := do
  let c ← s.front?
  c.isDigit.then (go s 0)
where go (s : String.Slice) (acc : Nat) : Nat × String.Slice :=
  match s.front? with
  | none => (acc, s)
  | some c =>
    if let some i := charToInt c
    then go s.popFront (10 * acc + i)
    else (acc, s)

def parseBase (s : String.Slice) : Except ParseError (Address × String.Slice) :=
  match s.front? with
  | some '.' => pure (current, s.popFront)
  | some '$' => pure (last, s.popFront)
  | some '\'' => do
    let some mark := s.popFront.front? | throw (.absentMark)
    mark.isLower
      |>.thenSome (marked mark, s.drop 2)
      |>.okOr (.invalidMark mark)
  | _ =>
    if let some (i, s) := parseInteger s
    then pure (.absolute i, s)
    else pure (implied, s)

partial def parse (s : String.Slice) : Except ParseError (Address × String.Slice) := do
  let (base, s) ← parseBase (s.dropWhile Char.isWhitespace)
  go base s
where go (base : Address) (s : String.Slice) := do
  let s := s.dropWhile Char.isWhitespace
  let opt : Option (Int × String.Slice) := match s.front? with
  | some '+' => some (1, s.popFront)
  | some '-' => some (-1, s.popFront)
  | some c => c.isDigit.thenSome (1, s)
  | none => none
  let opt := opt.map λ (sign, s) =>
    if let some (i, s) := parseInteger s
    then (sign * i, s)
    else (sign, s)
  match opt with
  | some (i, s) =>
    let base := if let .implied := base then current else base
    go (.offset base i) s
  | none => pure (base, s)

inductive Separator
  | comma
  | semicolon
  deriving BEq

def Separator.parse (c : Char) : Option Address.Separator :=
  match c with
  | ',' => pure .comma
  | ';' => pure .semicolon
  | _ => none

inductive Chain
  | chained (addr : Address) (sep : Separator) (rest : Chain)
  | address (addr : Address)
  deriving BEq

def Chain.length (chain : Chain) : Nat :=
  if chain == .address .implied then 0 else go chain
where go chain :=
    match chain with
    | .address _ => 1
    | .chained _ _ rest => 1 + go rest

partial def Chain.parse (s : String.Slice) : Except ParseError (Chain × String.Slice) := do
  let (addr, s) ← Address.parse s
  match s.front? >>= Separator.parse with
  | .none => pure (.address addr, s)
  | .some sep =>
    let (chainRest, s) ← Chain.parse s.popFront
    pure (.chained addr sep chainRest, s)

structure Context where
  currentLine : Nat
  lastLine : Nat
  marks : List (Char × Nat) := []

end Address

inductive Command.Kind where
  | print
  | null
  | quit

inductive Command.Suffix where
  | print
  | list
  | number

structure Command.Raw where
  kind : Kind
  addrs : Address.Chain
  suffix : Option Suffix := none

inductive Command where
  | print (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | null (line : Nat)
  | quit

inductive Command.Error
  | ofAddrError (err : Address.ParseError)
  | unexpectedNumAddresses (nAddr : Nat)
  | unknownCommand (input : String)
  | unsetMark (mark : Char)
  | lineOutOfRange (line : Int)
  | backwardsRange (first : Nat) (last : Nat)

def Command.Kind.parse (input : String.Slice) : Except Error (Kind × String.Slice) :=
  match input.front? with
  | none => pure (null, input)
  | some 'p' => pure (print, input.popFront)
  | some 'q' => pure (quit, input.popFront)
  | _ => throw (.unknownCommand input.toString)

def Command.Kind.acceptsSuffix (kind : Kind) : Bool :=
  match kind with
  | .print => true
  | .null | .quit => false

def Command.Suffix.parse (c : Char) : Option Suffix :=
  match c with
  | 'p' => pure .print
  | 'l' => pure .list
  | 'n' => pure .number
  | _ => none

def Command.Raw.parse (input : String.Slice) : Except Error Raw := do
  let (addrs, input) ← Address.Chain.parse input |>.mapError .ofAddrError
  let (kind, rest) ← Kind.parse input
  if rest.isEmpty then return { kind, addrs }
  let some suffix := rest.front? >>= Suffix.parse | throw (.unknownCommand input.toString)
  unless kind.acceptsSuffix && rest.popFront.isEmpty do throw (.unknownCommand input.toString)
  pure { kind, addrs, suffix }

def Command.Raw.resolve (context : Address.Context) (raw : Raw) : Except Error Command := do
  let nAddrs := raw.addrs.length
  match raw.kind with
  -- XXX: dummy
  | .print => return .print 0 0 raw.suffix
  | .null => return .null 0
  | .quit =>
    if nAddrs != 0 then throw (.unexpectedNumAddresses nAddrs)
    return .quit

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
  let context : Address.Context := { currentLine := state.currentLine, lastLine := state.buffer.size }
  match Command.Raw.parse line >>= Command.Raw.resolve context with
  | .ok .quit => pure ()
  | .error _err =>
    let msg := if state.terse then "?" else s!"invalid: `{line}`"
    IO.println msg
    run state
  | _ =>
    IO.println "oops, unimplemented"
    run state

public def entry (args : List String) : IO Unit := do
  let cfg ← Config.parse args |> IO.ofExcept
  let state ← State.fromConfig cfg
  Repl.run state
