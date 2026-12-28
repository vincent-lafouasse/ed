module

import Base.Extension.Ascii
import Base.Extension.Bool
import Base.Extension.Option
public import Base.Extension.ByteArray
public import Base.Collections.ByteSlice

-- address ----------------------------------------------

public inductive SearchDirection where
  | forward
  | backward
  deriving Repr

public inductive Address where
  | implied
  | current
  | last
  | absolute (n : Nat)
  | search (dir : SearchDirection) (re : ByteArray)
  | offset (base : Address) (n : Int)
  | marked (mark : UInt8)

namespace Address

public protected def repr : Address → String
  | implied => "implied"
  | current => "."
  | last => "$"
  | absolute n => s!"{n}"
  | search .forward re => s!"/{_root_.repr re}/"
  | search .backward re => s!"?{_root_.repr re}?"
  | offset base n => if n < 0 then s!"{base.repr}{n}" else s!"{base.repr}+{n}"
  | marked mark => s!"'{Char.ofUInt8 mark}"

public instance : Repr Address where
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
public partial def parseInteger (s : My.ByteSlice) : My.ByteSlice × Option Nat :=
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
public partial def parse (s : My.ByteSlice) : Except ParseError (Address × My.ByteSlice) := do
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

public inductive Separator
  | comma
  | semicolon
  deriving Repr

def Separator.parse (c : UInt8) : Option Address.Separator :=
  match Char.ofUInt8 c with
  | ',' => pure .comma
  | ';' => pure .semicolon
  | _ => none

public inductive Chain
  | chained (addr : Address) (sep : Separator) (rest : Chain)
  | address (addr : Address)

public protected def Chain.repr : Chain → String
  | .address addr => addr.repr
  | .chained addr .comma rest => s!"{addr.repr}, {rest.repr}"
  | .chained addr .semicolon rest => s!"{addr.repr}; {rest.repr}"

public instance : Repr Chain where
  reprPrec chain _prec := s!"[{chain.repr}]"

public def Chain.length (chain : Chain) : Nat :=
  if let .address .implied := chain then 0 else go chain
where go chain :=
  match chain with
  | .address _ => 1
  | .chained _ _ rest => 1 + go rest

-- COWARD Chain.parse
public partial def Chain.parse (s : My.ByteSlice) : Except ParseError (Chain × My.ByteSlice) := do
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

public inductive ResolveError
  | unknownMark (mark : UInt8)
  | lineOutOfRange (line : Int)
  | unimplementedSearch

public def resolve (addr : Address) (ctx : Context) : Except ResolveError (Option Int) := do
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

public def Chain.resolve1 (chain : Chain) (ctx : Context) : Except ResolveError (Option Int) := do
  return (← chain.resolve ctx) >>= Array.back?

public def Chain.resolve2 (chain : Chain) (ctx : Context) : Except ResolveError (Option (Int × Int)) := do
  return (← chain.resolve ctx) >>= λ addrs =>
    match h : addrs.size with
    | n + 2 => .some (addrs[n], addrs[n + 1])
    | n + 1 => .some (addrs[n], addrs[n])
    | 0 => none

end Address
