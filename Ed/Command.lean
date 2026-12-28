module

import Base.Extension.Ascii
import Base.Extension.Bool
import Base.Extension.Option
import Base.Extension.String
import Base.Combinator
public import Base.Extension.ByteArray
public import Base.Collections.ByteSlice
public meta import Base.Collections.ByteSlice

-- address ----------------------------------------------

inductive SearchDirection where
  | forward
  | backward
  deriving Repr

inductive Address where
  | implied
  | current
  | last
  | absolute (n : Nat)
  | search (dir : SearchDirection) (re : ByteArray)
  | offset (base : Address) (n : Int)
  | marked (mark : UInt8)

namespace Address

protected def repr : Address → String
  | implied => "implied"
  | current => "."
  | last => "$"
  | absolute n => s!"{n}"
  | search .forward re => s!"/{_root_.repr re}/"
  | search .backward re => s!"?{_root_.repr re}?"
  | offset base n => if n < 0 then s!"{base.repr}{n}" else s!"{base.repr}+{n}"
  | marked mark => s!"'{Char.ofUInt8 mark}"

instance : Repr Address where
  reprPrec addr _prec := addr.repr

-- address parsing --------------------------------------

public inductive ParseError where
  | invalidMark (mark : UInt8)
  | absentMark
  | unimplementedSearch
  deriving Inhabited, Repr

def asciiDigitToNat (c : UInt8) : Option Nat :=
  c.isDigit.thenSome (c - '0'.toUInt8).toNat

-- COWARD parseInteger
partial def parseInteger (s : My.ByteSlice) : My.ByteSlice × Option Nat :=
  if s.front?.filter UInt8.isDigit |>.isSome then
    go s 0
  else
    (s, .none)
where go (s : My.ByteSlice) (acc : Nat) :=
  match s.front? with
  | none => (s, .some acc)
  | some c =>
    if let some i := asciiDigitToNat c
    then go s.popFront (10 * acc + i)
    else (s, .some acc)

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
    return if let (s, .some i) := parseInteger s
    then (.absolute i, s)
    else (.implied, s)

def parseSign (s : My.ByteSlice) : My.ByteSlice × Option Int :=
  match s.front? <&> Char.ofUInt8 with
  | some '+' => (s.popFront, .some 1)
  | some '-' => (s.popFront, .some (-1))
  | _ => (s, .none)

def skipWhitespace (s : My.ByteSlice) := s.dropWhile UInt8.isWhitespace

-- COWARD Address.parse
partial def parse (s : My.ByteSlice) : Except ParseError (Address × My.ByteSlice) := do
  let (base, s) ← parseBase (skipWhitespace s)
  go base s
where go (base : Address) (s : My.ByteSlice) := do
  let s := skipWhitespace s
  let (s, sign) := parseSign s
  let (s, i) := parseInteger s
  let off : Option Int := match sign, i with
  | .some sign, .some i => sign * (i : Int)
  | .none, .some i => (i : Int)
  | .some sign, .none => sign
  | .none, .none => .none
  match off with
  | .some i =>
    let base := if let .implied := base then current else base
    go (.offset base i) s
  | .none => pure (base, s)

-- address chain ----------------------------------------

inductive Separator
  | comma
  | semicolon
  deriving Repr

def Separator.parse (c : UInt8) : Option Address.Separator :=
  match Char.ofUInt8 c with
  | ',' => pure .comma
  | ';' => pure .semicolon
  | _ => none

inductive Chain
  | chained (addr : Address) (sep : Separator) (rest : Chain)
  | address (addr : Address)

protected def Chain.repr : Chain → String
  | .address addr => addr.repr
  | .chained addr .comma rest => s!"{addr.repr}, {rest.repr}"
  | .chained addr .semicolon rest => s!"{addr.repr}; {rest.repr}"

instance : Repr Chain where
  reprPrec chain _prec := s!"[{chain.repr}]"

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

-- address resolution -----------------------------------

public structure Context where
  currentLine : Nat
  lastLine : Nat
  marks : List (UInt8 × Nat) := []

inductive ResolveError
  | unknownMark (mark : UInt8)
  | lineOutOfRange (line : Int)
  | unimplementedSearch

def resolve (addr : Address) (ctx : Context) : Except ResolveError (Option Int) := do
  match addr with
  | .current => return some ctx.currentLine
  | .last => return some ctx.lastLine
  | .implied => return none
  | .absolute n => return some n
  | .search _dir _re => throw .unimplementedSearch
  | .offset base n => return (← resolve base ctx).map (· + n)
  | .marked mark => return some (← ctx.marks.lookup mark |>.okOr (.unknownMark mark))

def Context.moveIfSemicolon (ctx : Context) (sep : Separator) (line : Int) :
    Except ResolveError Context := do
  match sep with
  | .comma => return ctx
  | .semicolon =>
    if line < 0 || line > ctx.lastLine then throw (.lineOutOfRange line)
    return { ctx with currentLine := line.toNat }

def Chain.resolve (chain : Chain) (ctx : Context) : Except ResolveError (Option (Array Int)) := do
  match chain with
  | .address addr => return (← addr.resolve ctx).map λ addr => #[addr]
  | .chained addr sep rest =>
    let given ← addr.resolve ctx
    let first := given.getD (if let .comma := sep then 1 else ctx.currentLine)
    let next_if_implied := given.getD ctx.lastLine
    resolveRest rest (← ctx.moveIfSemicolon sep first) #[first] next_if_implied
where resolveRest (chain : Chain) (ctx : Context) (acc : Array Int) (if_implied : Int) := do
  match chain with
  | .address addr => return acc.push ((← addr.resolve ctx).getD if_implied)
  | .chained addr sep rest =>
    let line := (← addr.resolve ctx).getD if_implied
    resolveRest rest (← ctx.moveIfSemicolon sep line) (acc.push line) line

def Chain.resolve1 (chain : Chain) (ctx : Context) : Except ResolveError (Option Int) := do
  return (← chain.resolve ctx) >>= Array.back?

def Chain.resolve2 (chain : Chain) (ctx : Context) : Except ResolveError (Option (Int × Int)) := do
  return (← chain.resolve ctx) >>= λ addrs =>
    match h : addrs.size with
    | n + 2 => .some (addrs[n], addrs[n + 1])
    | n + 1 => .some (addrs[n], addrs[n])
    | 0 => none

end Address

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
  suffix : Option Suffix := none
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

def Command.Kind.expectsArgument (kind : Kind) (rest : My.ByteSlice) : Bool :=
  match kind with
  | .edit | .forceEdit | .filename | .read | .write => rest.front?.any UInt8.isWhitespace
  | .move | .copy | .scroll => (rest.front? >>= Suffix.parse).isNone
  | .mark | .shell | .substitute => true
  | .global | .interactiveGlobal | .globalNonMatched | .interactiveGlobalNonMatched => true
  | _ => false

def Command.Kind.parseArgument (kind : Kind) (rest : My.ByteSlice) :
    Except Error (ByteArray × My.ByteSlice) := do
  match kind with
  | .edit | .forceEdit | .filename | .read | .write =>
    return (rest.dropWhile UInt8.isWhitespace |>.toByteArray, .empty)
  | .mark => return (rest.take 1 |>.toByteArray, rest.popFront)
  | .scroll =>
    return (rest.takeWhile UInt8.isDigit |>.toByteArray, rest.dropWhile UInt8.isDigit)
  | .move | .copy =>
    let (_, afterAddr) ← Address.parse rest |>.mapError .ofAddrError
    return (rest.take (rest.size - afterAddr.size) |>.toByteArray, afterAddr)
  | _ => return (rest.toByteArray, .empty)

def Command.Kind.parse (input : My.ByteSlice) : Except Error (Kind × ByteArray) :=
  input.front?
    |> Command.Kind.recognise
    |>.map (λ kind => (kind, input.popFront.toByteArray))
    |>.okOr (.unknownCommand input.toByteArray)

def Command.Raw.parse (input : My.ByteSlice) : Except Error Raw := do
  let (addrs, input) ← Address.Chain.parse input |>.mapError .ofAddrError
  let (kind, rest) ← Kind.parse input
  let rest : My.ByteSlice := rest
  let (argument, rest) ←
    if kind.expectsArgument rest
    then kind.parseArgument rest
    else pure (ByteArray.empty, rest)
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
  | lastSucc

def DefaultAddr1.get (self : DefaultAddr1) (ctx : Address.Context) : Nat :=
  match self with
  | .curr => ctx.currentLine
  | .currSucc => ctx.currentLine + 1
  | .last => ctx.lastLine
  | .lastSucc => ctx.lastLine + 1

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

def Command.markName (argument : ByteArray) : Except Error UInt8 :=
  My.ByteSlice.front? argument |>.filter UInt8.isLower |>.okOr (.invalidArgument argument)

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
  let addrs := raw.addrs
  let suffix := raw.suffix
  let len := raw.addrs.length
  match raw.kind with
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
  | .scroll => make1 ctx addrs .currSucc (.scroll (← scrollCount raw.argument) suffix) .rejectZero
  | .help => make0 len (.help suffix)
  | .helpMode => make0 len (.helpMode suffix)
  | .promptMode => make0 len (.promptMode suffix)
  | .undo => make0 len (.undo suffix)
  | .edit => make0 len (.edit (← fileName raw.argument))
  | .forceEdit => make0 len (.forceEdit (← fileName raw.argument))
  | .filename => make0 len (.filename (← fileName raw.argument))
  | .global => make2 ctx addrs .all (.global (← nonEmpty raw.argument)) .rejectZero
  | .interactiveGlobal =>
    make2 ctx addrs .all (.interactiveGlobal (← nonEmpty raw.argument)) .rejectZero
  | .mark => make1 ctx addrs .curr (.mark (← markName raw.argument) suffix) .rejectZero
  | .move =>
    let dest ← destination ctx raw.argument
    let (first, last) ← resolveRange ctx addrs .currCurr .rejectZero
    if first ≤ dest && dest < last then throw (.destinationInsideRange dest)
    return .move dest suffix first last
  | .read => make1 ctx addrs .last (.read (← fileName raw.argument)) .allowZero
  | .substitute => make2 ctx addrs .currCurr (.substitute (← nonEmpty raw.argument)) .rejectZero
  | .copy =>
    make2 ctx addrs .currCurr (.copy (← destination ctx raw.argument) suffix) .rejectZero
  | .globalNonMatched =>
    make2 ctx addrs .all (.globalNonMatched (← nonEmpty raw.argument)) .rejectZero
  | .interactiveGlobalNonMatched =>
    make2 ctx addrs .all (.interactiveGlobalNonMatched (← nonEmpty raw.argument)) .rejectZero
  | .write =>
    let zero := if len = 0 then .allowZero else .rejectZero
    make2 ctx addrs .all (.write (← fileName raw.argument)) zero
  | .shell =>
    let some command := String.fromUTF8? raw.argument | throw (.invalidArgument raw.argument)
    make0 len (.shell command)

public def Command.parse (context : Address.Context) (input : My.ByteSlice) :
    Except Error Command :=
  Raw.parse input >>= Raw.resolve context
