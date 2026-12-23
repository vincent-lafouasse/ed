module

import Base.Bool
import Base.Option
import Base.String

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

public inductive ParseError where
  | invalidMark (mark : Char)
  | absentMark
  | unimplementedSearch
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
  | some '/' | some '?' => throw .unimplementedSearch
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

public structure Context where
  currentLine : Nat
  lastLine : Nat
  marks : List (Char × Nat) := []

end Address

public inductive Command.Kind where
  | append
  | change
  | delete
  | edit
  | forceEdit
  | filename
  | global
  | interactiveGlobal
  | help
  | helpMode
  | insert
  | join
  | mark
  | list
  | move
  | number
  | print
  | promptMode
  | quit
  | forceQuit
  | read
  | substitute
  | copy
  | undo
  | globalNonMatched
  | interactiveGlobalNonMatched
  | write
  | scroll
  | lineNumber
  | shell
  | null

public inductive Command.Suffix where
  | print
  | list
  | number

structure Command.Raw where
  kind : Kind
  addrs : Address.Chain
  argument : String := ""
  suffix : Option Suffix := none

public inductive Command where
  | append (line : Nat) (suffix : Option Command.Suffix)
  | change (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | delete (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | edit (file : Option String)
  | forceEdit (file : Option String)
  | filename (file : Option String)
  | global (first : Nat) (last : Nat) (argument : String)
  | interactiveGlobal (first : Nat) (last : Nat) (argument : String)
  | help (suffix : Option Command.Suffix)
  | helpMode (suffix : Option Command.Suffix)
  | insert (line : Nat) (suffix : Option Command.Suffix)
  | join (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | mark (line : Nat) (name : Char) (suffix : Option Command.Suffix)
  | list (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | move (first : Nat) (last : Nat) (destination : Nat) (suffix : Option Command.Suffix)
  | number (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | print (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | promptMode (suffix : Option Command.Suffix)
  | quit
  | forceQuit
  | read (line : Nat) (file : Option String)
  | substitute (first : Nat) (last : Nat) (argument : String)
  | copy (first : Nat) (last : Nat) (destination : Nat) (suffix : Option Command.Suffix)
  | undo (suffix : Option Command.Suffix)
  | globalNonMatched (first : Nat) (last : Nat) (argument : String)
  | interactiveGlobalNonMatched (first : Nat) (last : Nat) (argument : String)
  | write (first : Nat) (last : Nat) (file : Option String)
  | scroll (line : Nat) (count : Option Nat) (suffix : Option Command.Suffix)
  | lineNumber (line : Nat) (suffix : Option Command.Suffix)
  | shell (command : String)
  | null (line : Nat)

public inductive Command.Error
  | ofAddrError (err : Address.ParseError)
  | unexpectedNumAddresses (nAddr : Nat)
  | unknownCommand (input : String)
  | unsetMark (mark : Char)
  | lineOutOfRange (line : Int)
  | backwardsRange (first : Nat) (last : Nat)
  | invalidArgument (argument : String)
  | destinationInsideRange (line : Nat)
  | unimplemented (kind : Kind)

def Command.Kind.parse (input : String.Slice) : Except Error (Kind × String.Slice) :=
  match input.front? with
  | none => pure (null, input)
  | some 'a' => pure (append, input.popFront)
  | some 'c' => pure (change, input.popFront)
  | some 'd' => pure (delete, input.popFront)
  | some 'e' => pure (edit, input.popFront)
  | some 'E' => pure (forceEdit, input.popFront)
  | some 'f' => pure (filename, input.popFront)
  | some 'g' => pure (global, input.popFront)
  | some 'G' => pure (interactiveGlobal, input.popFront)
  | some 'h' => pure (help, input.popFront)
  | some 'H' => pure (helpMode, input.popFront)
  | some 'i' => pure (insert, input.popFront)
  | some 'j' => pure (join, input.popFront)
  | some 'k' => pure (mark, input.popFront)
  | some 'l' => pure (list, input.popFront)
  | some 'm' => pure (move, input.popFront)
  | some 'n' => pure (number, input.popFront)
  | some 'p' => pure (print, input.popFront)
  | some 'P' => pure (promptMode, input.popFront)
  | some 'q' => pure (quit, input.popFront)
  | some 'Q' => pure (forceQuit, input.popFront)
  | some 'r' => pure (read, input.popFront)
  | some 's' => pure (substitute, input.popFront)
  | some 't' => pure (copy, input.popFront)
  | some 'u' => pure (undo, input.popFront)
  | some 'v' => pure (globalNonMatched, input.popFront)
  | some 'V' => pure (interactiveGlobalNonMatched, input.popFront)
  | some 'w' => pure (write, input.popFront)
  | some 'z' => pure (scroll, input.popFront)
  | some '=' => pure (lineNumber, input.popFront)
  | some '!' => pure (shell, input.popFront)
  | _ => throw (.unknownCommand input.toString)

def Command.Kind.acceptsSuffix (kind : Kind) : Bool :=
  match kind with
  | .edit | .forceEdit | .filename | .quit | .forceQuit => false
  | .read | .write | .shell | .null => false
  | _ => true

def Command.Suffix.parse (c : Char) : Option Suffix :=
  match c with
  | 'p' => pure .print
  | 'l' => pure .list
  | 'n' => pure .number
  | _ => none

def Command.Kind.expectsArgument (kind : Kind) (rest : String.Slice) : Bool :=
  match kind with
  | .edit | .forceEdit | .filename | .read | .write => rest.front?.any Char.isWhitespace
  | .move | .copy | .scroll => (rest.front? >>= Suffix.parse).isNone
  | .mark | .shell | .substitute => true
  | .global | .interactiveGlobal | .globalNonMatched | .interactiveGlobalNonMatched => true
  | _ => false

def Command.Raw.parse (input : String.Slice) : Except Error Raw := do
  let (addrs, input) ← Address.Chain.parse input |>.mapError .ofAddrError
  let (kind, rest) ← Kind.parse input
  if rest.isEmpty then return { kind, addrs }
  if kind.expectsArgument rest then throw (.unimplemented kind)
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
  | kind => throw (.unimplemented kind)

public def Command.parse (context : Address.Context) (input : String.Slice) : Except Error Command :=
  Raw.parse input >>= Raw.resolve context
