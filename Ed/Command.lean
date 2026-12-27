module

import Base.Extension.Ascii
import Base.Extension.Bool
import Base.Extension.Option
import Base.Extension.String
public import Base.Collections.ByteSlice

inductive SearchDirection where
  | forward
  | backward

inductive Address where
  | implied
  | current
  | last
  | absolute (n : Nat)
  | search (dir : SearchDirection) (re : ByteArray)
  | offset (base : Address) (n : Int)
  | marked (mark : UInt8)

namespace Address

public inductive ParseError where
  | invalidMark (mark : UInt8)
  | absentMark
  | unimplementedSearch
  deriving Inhabited

def asciiDigitToInt (ascii : UInt8) : Option Nat :=
  let zero := '0'.toUInt8
  let nine := '9'.toUInt8
  if ascii ∈ (zero...=nine) then
    (ascii - zero).toNat
  else none

-- XXX is this really partial
-- COWARD parseInteger
partial def parseInteger (s : My.ByteSlice) : Option (Nat × My.ByteSlice) := do
  let c ← s.front?
  c.isDigit.then (go s 0)
where go (s : My.ByteSlice) (acc : Nat) : Nat × My.ByteSlice :=
  match s.front? with
  | none => (acc, s)
  | some c =>
    if let some i := asciiDigitToInt c
    then go s.popFront (10 * acc + i)
    else (acc, s)

def parseBase (s : My.ByteSlice) : Except ParseError (Address × My.ByteSlice) :=
  match s.front? <&> Char.ofUInt8 with
  | some '.' => pure (.current, s.popFront)
  | some '$' => pure (.last, s.popFront)
  | some '\'' => do
    let some mark := s.popFront.front? | throw (.absentMark)
    mark.isLower
      |>.thenSome (marked mark, s.drop 2)
      |>.okOr (.invalidMark mark)
  | some '/' | some '?' => throw .unimplementedSearch
  | _ =>
    if let some (i, s) := parseInteger s
    then pure (.absolute i, s)
    else pure (.implied, s)

-- XXX is this really partial
-- COWARD Address.parse
partial def parse (s : My.ByteSlice) : Except ParseError (Address × My.ByteSlice) := do
  let (base, s) ← parseBase s
  go base s
where go (base : Address) (s : My.ByteSlice) := do
  let opt : Option (Int × My.ByteSlice) :=
    match s.front? <&> Char.ofUInt8 with
    | some '+' => some (1, s.popFront)
    | some '-' => some (-1, s.popFront)
    | _ => none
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

def Separator.parse (c : UInt8) : Option Address.Separator :=
  match Char.ofUInt8 c with
  | ',' => pure .comma
  | ';' => pure .semicolon
  | _ => none

inductive Chain
  | chained (addr : Address) (sep : Separator) (rest : Chain)
  | address (addr : Address)

def Chain.length (chain : Chain) : Nat :=
  if let .address .implied := chain then 0 else go chain
where go chain :=
  match chain with
  | .address _ => 1
  | .chained _ _ rest => 1 + go rest

-- COWARD Chain.parse
partial def Chain.parse (s : My.ByteSlice) : Except ParseError (Chain × My.ByteSlice) := do
  let (addr, s) ← Address.parse s
  match s.front? >>= Separator.parse with
  | .none => pure (.address addr, s)
  | .some sep =>
    let (chainRest, s) ← Chain.parse s.popFront
    pure (.chained addr sep chainRest, s)

public structure Context where
  currentLine : Nat
  lastLine : Nat
  marks : List (UInt8 × Nat) := []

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
  argument : ByteArray := ByteArray.empty
  suffix : Option Suffix := none

public inductive Command where
  | append (line : Nat) (suffix : Option Command.Suffix)
  | change (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | delete (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | edit (file : Option System.FilePath)
  | forceEdit (file : Option System.FilePath)
  | filename (file : Option System.FilePath)
  | global (first : Nat) (last : Nat) (argument : ByteArray)
  | interactiveGlobal (first : Nat) (last : Nat) (argument : ByteArray)
  | help (suffix : Option Command.Suffix)
  | helpMode (suffix : Option Command.Suffix)
  | insert (line : Nat) (suffix : Option Command.Suffix)
  | join (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | mark (line : Nat) (name : UInt8) (suffix : Option Command.Suffix)
  | list (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | move (first : Nat) (last : Nat) (destination : Nat) (suffix : Option Command.Suffix)
  | number (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | print (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | promptMode (suffix : Option Command.Suffix)
  | quit
  | forceQuit
  | read (line : Nat) (file : Option System.FilePath)
  | substitute (first : Nat) (last : Nat) (argument : ByteArray)
  | copy (first : Nat) (last : Nat) (destination : Nat) (suffix : Option Command.Suffix)
  | undo (suffix : Option Command.Suffix)
  | globalNonMatched (first : Nat) (last : Nat) (argument : ByteArray)
  | interactiveGlobalNonMatched (first : Nat) (last : Nat) (argument : ByteArray)
  | write (first : Nat) (last : Nat) (file : Option System.FilePath)
  | scroll (line : Nat) (count : Option Nat) (suffix : Option Command.Suffix)
  | lineNumber (line : Nat) (suffix : Option Command.Suffix)
  | shell (command : String)
  | null (line : Nat)

public inductive Command.Error
  | ofAddrError (err : Address.ParseError)
  | unexpectedNumAddresses (nAddr : Nat)
  | unknownCommand (input : ByteArray)
  | unsetMark (mark : UInt8)
  | lineOutOfRange (line : Int)
  | backwardsRange (first : Nat) (last : Nat)
  | invalidArgument (argument : ByteArray)
  | destinationInsideRange (line : Nat)
  | unimplemented (kind : Kind)

def Command.Kind.recognise (c : Option UInt8) : Option Command.Kind :=
  match c <&> Char.ofUInt8 with
  | none => .some null
  | some 'a' => .some .append
  | some 'c' => .some .change
  | some 'd' => .some .delete
  | some 'e' => .some .edit
  | some 'E' => .some .forceEdit
  | some 'f' => .some .filename
  | some 'g' => .some .global
  | some 'G' => .some .interactiveGlobal
  | some 'h' => .some .help
  | some 'H' => .some .helpMode
  | some 'i' => .some .insert
  | some 'j' => .some .join
  | some 'k' => .some .mark
  | some 'l' => .some .list
  | some 'm' => .some .move
  | some 'n' => .some .number
  | some 'p' => .some .print
  | some 'P' => .some .promptMode
  | some 'q' => .some .quit
  | some 'Q' => .some .forceQuit
  | some 'r' => .some .read
  | some 's' => .some .substitute
  | some 't' => .some .copy
  | some 'u' => .some .undo
  | some 'v' => .some .globalNonMatched
  | some 'V' => .some .interactiveGlobalNonMatched
  | some 'w' => .some .write
  | some 'z' => .some .scroll
  | some '=' => .some .lineNumber
  | some '!' => .some .shell
  | _ => none

def Command.Kind.parse (input : My.ByteSlice) : Except Error (Kind × ByteArray) :=
  -- XXX duplication. just map after
  match input.front? <&> Char.ofUInt8 with
  | none => pure (null, input.toByteArray)
  | some 'a' => pure (append, input.popFront.toByteArray)
  | some 'c' => pure (change, input.popFront.toByteArray)
  | some 'd' => pure (delete, input.popFront.toByteArray)
  | some 'e' => pure (edit, input.popFront.toByteArray)
  | some 'E' => pure (forceEdit, input.popFront.toByteArray)
  | some 'f' => pure (filename, input.popFront.toByteArray)
  | some 'g' => pure (global, input.popFront.toByteArray)
  | some 'G' => pure (interactiveGlobal, input.popFront.toByteArray)
  | some 'h' => pure (help, input.popFront.toByteArray)
  | some 'H' => pure (helpMode, input.popFront.toByteArray)
  | some 'i' => pure (insert, input.popFront.toByteArray)
  | some 'j' => pure (join, input.popFront.toByteArray)
  | some 'k' => pure (mark, input.popFront.toByteArray)
  | some 'l' => pure (list, input.popFront.toByteArray)
  | some 'm' => pure (move, input.popFront.toByteArray)
  | some 'n' => pure (number, input.popFront.toByteArray)
  | some 'p' => pure (print, input.popFront.toByteArray)
  | some 'P' => pure (promptMode, input.popFront.toByteArray)
  | some 'q' => pure (quit, input.popFront.toByteArray)
  | some 'Q' => pure (forceQuit, input.popFront.toByteArray)
  | some 'r' => pure (read, input.popFront.toByteArray)
  | some 's' => pure (substitute, input.popFront.toByteArray)
  | some 't' => pure (copy, input.popFront.toByteArray)
  | some 'u' => pure (undo, input.popFront.toByteArray)
  | some 'v' => pure (globalNonMatched, input.popFront.toByteArray)
  | some 'V' => pure (interactiveGlobalNonMatched, input.popFront.toByteArray)
  | some 'w' => pure (write, input.popFront.toByteArray)
  | some 'z' => pure (scroll, input.popFront.toByteArray)
  | some '=' => pure (lineNumber, input.popFront.toByteArray)
  | some '!' => pure (shell, input.popFront.toByteArray)
  | _ => throw (.unknownCommand input.toByteArray)

def Command.Raw.parse (input : My.ByteSlice) : Except Error Raw := do
  let (addrs, input) ← Address.Chain.parse input |>.mapError .ofAddrError
  let (kind, rest) ← Kind.parse input
  unless rest.isEmpty do throw (.unimplemented kind)
  pure { kind, addrs }

def Command.Raw.resolve (_context : Address.Context) (raw : Raw) : Except Error Command := do
  let nAddrs := raw.addrs.length
  match raw.kind with
  -- XXX: dummy
  | .print => return .print 0 0 raw.suffix
  | .null => return .null 0
  | .quit =>
    if nAddrs != 0 then throw (.unexpectedNumAddresses nAddrs)
    return .quit
  | kind => throw (.unimplemented kind)

public def Command.parse (context : Address.Context) (input : My.ByteSlice) :
    Except Error Command :=
  Raw.parse input >>= Raw.resolve context
