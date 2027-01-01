module

import Base.Combinator
import Base.Extension.Ascii
import Base.Extension.Option
public import Base.Extension.ByteArray
public import Base.Collections.ByteSlice
public meta import Base.Collections.ByteSlice
public import Ed.Address
public meta import Ed.Address

-- command ----------------------------------------------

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
  deriving Repr

public inductive Command.Suffix where
  | print
  | list
  | number
  deriving Repr

structure Command.Raw where
  kind : Kind
  addrs : Address.Chain
  argument : ByteArray := ByteArray.empty
  suffix : Option Suffix := .none
  deriving Repr

public inductive Command where
  | append (suffix : Option Command.Suffix) (line : Nat)
  | change (suffix : Option Command.Suffix) (first : Nat) (last : Nat)
  | delete (suffix : Option Command.Suffix) (first : Nat) (last : Nat)
  | edit (file : Option System.FilePath)
  | forceEdit (file : Option System.FilePath)
  | filename (file : Option System.FilePath)
  | global (argument : ByteArray) (first : Nat) (last : Nat)
  | interactiveGlobal (argument : ByteArray) (first : Nat) (last : Nat)
  | help (suffix : Option Command.Suffix)
  | helpMode (suffix : Option Command.Suffix)
  | insert (suffix : Option Command.Suffix) (line : Nat)
  | join (suffix : Option Command.Suffix) (first : Nat) (last : Nat)
  | mark (name : UInt8) (suffix : Option Command.Suffix) (line : Nat)
  | list (suffix : Option Command.Suffix) (first : Nat) (last : Nat)
  | move (destination : Nat) (suffix : Option Command.Suffix) (first : Nat) (last : Nat)
  | number (suffix : Option Command.Suffix) (first : Nat) (last : Nat)
  | print (suffix : Option Command.Suffix) (first : Nat) (last : Nat)
  | promptMode (suffix : Option Command.Suffix)
  | quit
  | forceQuit
  | read (file : Option System.FilePath) (line : Nat)
  | substitute (argument : ByteArray) (first : Nat) (last : Nat)
  | copy (destination : Nat) (suffix : Option Command.Suffix) (first : Nat) (last : Nat)
  | undo (suffix : Option Command.Suffix)
  | globalNonMatched (argument : ByteArray) (first : Nat) (last : Nat)
  | interactiveGlobalNonMatched (argument : ByteArray) (first : Nat) (last : Nat)
  | write (file : Option System.FilePath) (first : Nat) (last : Nat)
  | scroll (count : Option Nat) (suffix : Option Command.Suffix) (line : Nat)
  | lineNumber (suffix : Option Command.Suffix) (line : Nat)
  | shell (command : String)
  | null (line : Nat)
  deriving Repr

public inductive Command.Error
  | ofAddrError (err : Address.Error)
  | unexpectedNumAddresses (nAddr : Nat)
  | unknownCommand (input : ByteArray)
  | unknownMark (mark : UInt8)
  | lineOutOfRange (line : Int)
  | backwardsRange (first : Nat) (last : Nat)
  | invalidArgument (argument : ByteArray)
  | destinationInsideRange (line : Nat)
  | unimplemented (kind : Kind)
  deriving Repr

-- command parsing --------------------------------------

def Command.Kind.recognise (c : Option UInt8) : Option Command.Kind :=
  match c <&> Char.ofUInt8 with
  | .none => .some null
  | .some 'a' => .some .append
  | .some 'c' => .some .change
  | .some 'd' => .some .delete
  | .some 'e' => .some .edit
  | .some 'E' => .some .forceEdit
  | .some 'f' => .some .filename
  | .some 'g' => .some .global
  | .some 'G' => .some .interactiveGlobal
  | .some 'h' => .some .help
  | .some 'H' => .some .helpMode
  | .some 'i' => .some .insert
  | .some 'j' => .some .join
  | .some 'k' => .some .mark
  | .some 'l' => .some .list
  | .some 'm' => .some .move
  | .some 'n' => .some .number
  | .some 'p' => .some .print
  | .some 'P' => .some .promptMode
  | .some 'q' => .some .quit
  | .some 'Q' => .some .forceQuit
  | .some 'r' => .some .read
  | .some 's' => .some .substitute
  | .some 't' => .some .copy
  | .some 'u' => .some .undo
  | .some 'v' => .some .globalNonMatched
  | .some 'V' => .some .interactiveGlobalNonMatched
  | .some 'w' => .some .write
  | .some 'z' => .some .scroll
  | .some '=' => .some .lineNumber
  | .some '!' => .some .shell
  | _ => .none

def Command.Suffix.parse (c : UInt8) : Option Suffix :=
  match Char.ofUInt8 c with
  | 'p' => .some .print
  | 'l' => .some .list
  | 'n' => .some .number
  | _ => .none

def Command.Kind.parse (input : My.ByteSlice) : Except Error (Kind × ByteArray) :=
  input.front?
    |> Command.Kind.recognise
    |>.map (λ kind => (kind, input.popFront.toByteArray))
    |>.okOr (.unknownCommand input.toByteArray)

def Command.Raw.parse (input : My.ByteSlice) : Except Error Raw := do
  let (addrs, rest) ← Address.Chain.parse input |>.mapError .ofAddrError
  let commandStr := rest.takeWhile (Combinator.not UInt8.isWhitespace)
  let (kind, commandRest) ← Kind.parse commandStr
  unless commandRest.isEmpty do throw (.unknownCommand commandStr.toByteArray)
  pure { kind, addrs }

-- command resolution -----------------------------------

def Command.withoutAddress (addrs : Address.Chain) (ctor : Command) : Except Error Command :=
  if addrs.length ≠ 0 then
    .error (.unexpectedNumAddresses addrs.length)
  else
    .ok ctor

def Command.checkAddr (ctx : Address.Context) (addr : Nat) (rejectZero : Bool) : Except Error Unit :=
  if (rejectZero && addr == 0) || addr > ctx.lastLine then
    .error (.lineOutOfRange addr)
  else
    .ok ()

def Command.checkRange (ctx : Address.Context) (first : Nat) (last : Nat) (rejectZero : Bool) : Except Error Unit := do
  let () ← checkAddr ctx first rejectZero
  let () ← checkAddr ctx last rejectZero
  if first > last then
    throw (.backwardsRange first last)
  else
    pure ()

inductive DefaultAddr1
  | curr
  | currSucc
  | last
  | lastSucc

def DefaultAddr1.get (self : DefaultAddr1) (ctx : Address.Context) : Nat :=
  match self with
  | .curr => ctx.currentLine
  | .currSucc => ctx.currentLine + 1
  | .last => ctx.lastLine
  | .lastSucc => ctx.lastLine + 1

inductive DefaultAddr2
  | currCurr
  | all

def DefaultAddr2.get (self : DefaultAddr2) (ctx : Address.Context) : Nat × Nat :=
  match self with
  | .currCurr => (ctx.currentLine, ctx.currentLine)
  | .all => (1, ctx.lastLine)

def Command.onLine (ctx : Address.Context) (addrs : Address.Chain) (default : DefaultAddr1) (ctor : Nat → Command) (rejectZero : Bool) : Except Error Command := do
  let resolved ← addrs.resolve1 ctx |>.mapError .ofAddrError
  let addr := resolved.getD (default.get ctx)
  let () ← checkAddr ctx addr rejectZero
  pure (ctor addr)

def Command.onRange (ctx : Address.Context) (addrs : Address.Chain) (default : DefaultAddr2) (ctor : Nat → Nat → Command) (rejectZero : Bool) : Except Error Command := do
  let resolved ← addrs.resolve2 ctx |>.mapError .ofAddrError
  let (first, last) := resolved.getD (default.get ctx)
  let () ← checkRange ctx first last rejectZero
  pure (ctor first last)

def Command.Raw.resolve (ctx : Address.Context) (raw : Raw) : Except Error Command := do
  let addrs := raw.addrs
  let suffix := raw.suffix
  match raw.kind with
  | .print => onRange ctx addrs .currCurr (.print suffix) true
  | .null => onLine ctx addrs .currSucc .null true
  | .quit => withoutAddress addrs .quit
  | .forceQuit => withoutAddress addrs .forceQuit
  | .lineNumber => onLine ctx addrs .last (.lineNumber suffix) false
  | kind => throw (.unimplemented kind)

public def Command.parse (context : Address.Context) (input : My.ByteSlice) :
    Except Error Command :=
  Raw.parse input >>= Raw.resolve context
