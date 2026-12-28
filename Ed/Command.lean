module

import Base.Extension.Ascii
import Base.Extension.Option
public import Base.Extension.ByteArray
public import Base.Collections.ByteSlice
public import Ed.Address
public meta import Base.Collections.ByteSlice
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

public inductive Command.Error
  | ofAddrError (err : Address.ParseError)
  | unexpectedNumAddresses (nAddr : Nat)
  | unknownCommand (input : ByteArray)
  | unknownMark (mark : UInt8)
  | lineOutOfRange (line : Int)
  | backwardsRange (first : Nat) (last : Nat)
  | invalidArgument (argument : ByteArray)
  | destinationInsideRange (line : Nat)
  deriving Repr

-- command parsing --------------------------------------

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

def Command.Kind.acceptsSuffix (kind : Kind) : Bool :=
  match kind with
  | .edit | .forceEdit | .filename | .quit | .forceQuit => false
  | .read | .write | .shell | .null => false
  | _ => true

def Command.Suffix.parse (c : UInt8) : Option Suffix :=
  match Char.ofUInt8 c with
  | 'p' => pure .print
  | 'l' => pure .list
  | 'n' => pure .number
  | _ => none

inductive Command.ArgumentKind
  | none
  | file
  | mark
  | count
  | destination
  | text

abbrev Command.Kind.argumentKind (kind : Kind) : ArgumentKind :=
  match kind with
  | .edit | .forceEdit | .filename | .read | .write => .file
  | .mark => .mark
  | .scroll => .count
  | .move | .copy => .destination
  | .shell | .substitute => .text
  | .global | .interactiveGlobal | .globalNonMatched | .interactiveGlobalNonMatched => .text
  | _ => .none

abbrev Command.ArgumentKind.Type (kind : ArgumentKind) : Type :=
  match kind with
  | .mark => UInt8
  | _ => ByteArray

instance (kind : Command.ArgumentKind) : Repr kind.Type :=
  match kind with
  | .mark => inferInstanceAs (Repr UInt8)
  | .none | .file | .count | .destination | .text => inferInstanceAs (Repr ByteArray)

def Command.ArgumentKind.parse (kind : ArgumentKind) (input : My.ByteSlice) :
    Except Error (kind.Type × My.ByteSlice) :=
  match kind with
  | .none => return (.empty, input)
  | .file => do
    unless input.front?.any UInt8.isWhitespace do return (.empty, input)
    return (input.dropWhile UInt8.isWhitespace |>.toByteArray, .empty)
  | .mark => do
    let some name := input.front?.filter UInt8.isLower
      | throw (.invalidArgument (input.take 1).toByteArray)
    return (name, input.popFront)
  | .count =>
    return (input.takeWhile UInt8.isDigit |>.toByteArray, input.dropWhile UInt8.isDigit)
  | .destination => do
    let (_, rest) ← Address.parse input |>.mapError .ofAddrError
    return (input.take (input.size - rest.size) |>.toByteArray, rest)
  | .text => return (input.toByteArray, .empty)

def Command.Kind.parse (input : My.ByteSlice) : Except Error (Kind × ByteArray) :=
  input.front?
    |> Command.Kind.recognise
    |>.map (λ kind => (kind, input.popFront.toByteArray))
    |>.okOr (.unknownCommand input.toByteArray)

structure Command.Raw where
  kind : Kind
  addrs : Address.Chain
  argument : kind.argumentKind.Type := by exact ByteArray.empty
  suffix : Option Suffix := none
  deriving Repr

def Command.Raw.parse (input : My.ByteSlice) : Except Error Raw := do
  let (addrs, input) ← Address.Chain.parse input |>.mapError .ofAddrError
  let (kind, rest) ← Kind.parse input
  let (argument, rest) ← kind.argumentKind.parse rest
  if rest.isEmpty then return { kind, addrs, argument }
  let some suffix := rest.front? >>= Suffix.parse | throw (.unknownCommand input.toByteArray)
  unless kind.acceptsSuffix && rest.popFront.isEmpty do throw (.unknownCommand input.toByteArray)
  pure { kind, addrs, argument, suffix }

-- command resolution -----------------------------------

def Command.make0 (len : Nat) (ctor : Command) : Except Error Command :=
  if len ≠ 0 then
    throw (.unexpectedNumAddresses len)
  else
    return ctor

inductive ZeroPolicy
  | allowZero
  | rejectZero

def ZeroPolicy.firstLine (self : ZeroPolicy) : Nat :=
  match self with
  | .allowZero => 0
  | .rejectZero => 1

def Command.Error.ofResolveError (err : Address.ResolveError) : Error :=
  match err with
  | .unknownMark name => .unknownMark name
  | .lineOutOfRange line => .lineOutOfRange line
  | .unimplementedSearch => .ofAddrError .unimplementedSearch

def Command.checkAddr (ctx : Address.Context) (addr : Int) (zero : ZeroPolicy) : Except Error Nat :=
  if addr < zero.firstLine || addr > ctx.lastLine then
    throw (.lineOutOfRange addr)
  else
    pure addr.toNat

def Command.checkRange (ctx : Address.Context) (first : Int) (last : Int) (zero : ZeroPolicy) : Except Error (Nat × Nat) := do
  let first ← checkAddr ctx first zero
  let last ← checkAddr ctx last zero
  if first > last then
    throw (.backwardsRange first last)
  else
    pure (first, last)

inductive DefaultAddr1
  | curr
  | currSucc
  | last

def DefaultAddr1.get (self : DefaultAddr1) (ctx : Address.Context) : Nat :=
  match self with
  | .curr => ctx.currentLine
  | .currSucc => ctx.currentLine + 1
  | .last => ctx.lastLine

inductive DefaultAddr2
  | currCurr
  | currSucc
  | all

def DefaultAddr2.get (self : DefaultAddr2) (ctx : Address.Context) : Int × Int :=
  match self with
  | .currCurr => (ctx.currentLine, ctx.currentLine)
  | .currSucc => (ctx.currentLine, ctx.currentLine + 1)
  | .all => (min 1 ctx.lastLine, ctx.lastLine)

def Command.make1 (ctx : Address.Context) (addrs : Address.Chain) (default : DefaultAddr1) (ctor : Nat → Command) (zero : ZeroPolicy) : Except Error Command := do
  let given ← addrs.resolve1 ctx |>.mapError .ofResolveError
  let addr := given.getD (default.get ctx)
  checkAddr ctx addr zero |>.map ctor

def Command.resolveRange (ctx : Address.Context) (addrs : Address.Chain) (default : DefaultAddr2)
    (zero : ZeroPolicy) : Except Error (Nat × Nat) := do
  let given ← addrs.resolve2 ctx |>.mapError .ofResolveError
  let (first, last) := given.getD (default.get ctx)
  checkRange ctx first last zero

def Command.make2 (ctx : Address.Context) (addrs : Address.Chain) (default : DefaultAddr2) (ctor : Nat → Nat → Command) (zero : ZeroPolicy) : Except Error Command :=
  resolveRange ctx addrs default zero |>.map λ (first, last) => ctor first last

def Command.scrollCount (argument : ByteArray) : Except Error (Option Nat) :=
  match Address.parseInteger argument |>.snd with
  | some 0 => throw (.invalidArgument argument)
  | count => pure count

def Command.fileName (argument : ByteArray) : Except Error (Option System.FilePath) := do
  if argument.isEmpty then return none
  let some name := String.fromUTF8? argument | throw (.invalidArgument argument)
  return some name

def Command.nonEmpty (argument : ByteArray) : Except Error ByteArray :=
  if argument.isEmpty then throw (.invalidArgument argument) else pure argument

def Command.destination (ctx : Address.Context) (argument : ByteArray) : Except Error Nat := do
  let (addr, _) ← Address.parse argument |>.mapError .ofAddrError
  let given ← addr.resolve ctx |>.mapError .ofResolveError
  let line := given.getD ctx.currentLine
  checkAddr ctx line .allowZero

def Command.Raw.resolve (ctx : Address.Context) (raw : Raw) : Except Error Command := do
  let { kind, addrs, argument, suffix } := raw
  let len := addrs.length
  match (dependent := true) kind with
  | .print => make2 ctx addrs .currCurr (.print suffix) .rejectZero
  | .null => make1 ctx addrs .currSucc .null .rejectZero
  | .quit => make0 len .quit
  | .forceQuit => make0 len .forceQuit
  | .lineNumber => make1 ctx addrs .last (.lineNumber suffix) .allowZero
  | .append => make1 ctx addrs .curr (.append suffix) .allowZero
  | .insert => make1 ctx addrs .curr (.insert suffix) .allowZero
  | .change => make2 ctx addrs .currCurr (.change suffix) .rejectZero
  | .delete => make2 ctx addrs .currCurr (.delete suffix) .rejectZero
  | .list => make2 ctx addrs .currCurr (.list suffix) .rejectZero
  | .number => make2 ctx addrs .currCurr (.number suffix) .rejectZero
  | .join => make2 ctx addrs .currSucc (.join suffix) .rejectZero
  | .scroll => make1 ctx addrs .currSucc (.scroll (← scrollCount argument) suffix) .rejectZero
  | .help => make0 len (.help suffix)
  | .helpMode => make0 len (.helpMode suffix)
  | .promptMode => make0 len (.promptMode suffix)
  | .undo => make0 len (.undo suffix)
  | .edit => make0 len (.edit (← fileName argument))
  | .forceEdit => make0 len (.forceEdit (← fileName argument))
  | .filename => make0 len (.filename (← fileName argument))
  | .global => make2 ctx addrs .all (.global (← nonEmpty argument)) .rejectZero
  | .interactiveGlobal =>
    make2 ctx addrs .all (.interactiveGlobal (← nonEmpty argument)) .rejectZero
  | .mark => make1 ctx addrs .curr (.mark argument suffix) .rejectZero
  | .move =>
    let dest ← destination ctx argument
    let (first, last) ← resolveRange ctx addrs .currCurr .rejectZero
    if first ≤ dest && dest < last then throw (.destinationInsideRange dest)
    return .move dest suffix first last
  | .read => make1 ctx addrs .last (.read (← fileName argument)) .allowZero
  | .substitute => make2 ctx addrs .currCurr (.substitute (← nonEmpty argument)) .rejectZero
  | .copy =>
    make2 ctx addrs .currCurr (.copy (← destination ctx argument) suffix) .rejectZero
  | .globalNonMatched =>
    make2 ctx addrs .all (.globalNonMatched (← nonEmpty argument)) .rejectZero
  | .interactiveGlobalNonMatched =>
    make2 ctx addrs .all (.interactiveGlobalNonMatched (← nonEmpty argument)) .rejectZero
  | .write =>
    let zero := if len = 0 then .allowZero else .rejectZero
    make2 ctx addrs .all (.write (← fileName argument)) zero
  | .shell =>
    let some command := String.fromUTF8? argument | throw (.invalidArgument argument)
    make0 len (.shell command)

public def Command.parse (context : Address.Context) (input : My.ByteSlice) :
    Except Error Command :=
  Raw.parse input >>= Raw.resolve context
