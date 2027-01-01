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

public inductive Address.Error where
  | invalidMark (mark : UInt8)
  | absentMark
  | unimplementedSearch
  | unimplementedMarks
  | unsupportedLongChain
  deriving Inhabited, Repr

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

def asciiDigitToNat (c : UInt8) : Option Nat :=
  c.isDigit.thenSome (c - '0'.toUInt8).toNat

-- COWARD parseInteger
public partial def parseInteger (s : My.ByteSlice) : Option Nat × My.ByteSlice :=
  if s.front?.filter UInt8.isDigit |>.isSome then
    go s 0
  else
    (.none, s)
where go (s : My.ByteSlice) (acc : Nat) :=
  match s.front? with
  | .none => (.some acc, s)
  | .some c =>
    if let .some i := asciiDigitToNat c
    then go s.popFront (10 * acc + i)
    else (.some acc, s)

def parseBase (s : My.ByteSlice) : Except Error (Address × My.ByteSlice) :=
  match s.front? <&> Char.ofUInt8 with
  | .some '.' => .ok (.current, s.popFront)
  | .some '$' => .ok (.last, s.popFront)
  | .some '\'' => do
    let .some mark := s.popFront.front? | throw (.absentMark)
    mark.isLower
      |>.thenSome (marked mark, s.drop 2)
      |>.okOr (.invalidMark mark)
  | .some '/' | .some '?' => .error .unimplementedSearch
  | _ =>
    if let (.some i, s) := parseInteger s
    then .ok (.absolute i, s)
    else .ok (.implied, s)

def parseSign (s : My.ByteSlice) : Option Int × My.ByteSlice :=
  match s.front? <&> Char.ofUInt8 with
  | .some '+' => (.some 1, s.popFront)
  | .some '-' => (.some (-1), s.popFront)
  | _ => (.none, s)

def skipWhitespace (s : My.ByteSlice) := s.dropWhile UInt8.isWhitespace

-- COWARD Address.parse
public partial def parse (s : My.ByteSlice) : Except Error (Address × My.ByteSlice) := do
  let (base, s) ← parseBase (skipWhitespace s)
  go base s
where go (base : Address) (s : My.ByteSlice) := do
  let s := skipWhitespace s
  let (sign, s) := parseSign s
  let (i, s) := parseInteger s
  let off : Option Int := match sign, i with
  | .some sign, .some i => .some (sign * (i : Int))
  | .none, .some i => .some (i : Int)
  | .some sign, .none => .some sign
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
  | ',' => .some .comma
  | ';' => .some .semicolon
  | _ => .none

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
public partial def Chain.parse (s : My.ByteSlice) : Except Error (Chain × My.ByteSlice) := do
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

def addOffset (off : Int) (n : Nat) : Nat :=
  match (n : Int) + off with
  | .ofNat i => i
  | _ => 0

def resolve (addr : Address) (ctx : Context) : Except Error (Option Nat) :=
  match addr with
  | .current => .ok (.some ctx.currentLine)
  | .last => .ok (.some ctx.lastLine)
  | .implied => .ok .none
  | .absolute n => .ok (.some n)
  | .search _dir _re => .error .unimplementedSearch
  | .offset base n => resolve base ctx |>.map (Option.map (addOffset n))
  | .marked _mark => .error .unimplementedMarks

def Chain.resolve (chain : Chain) (ctx : Context) : Except Error (Array Nat) :=
  match chain with
  | .chained _addr _sep _rest => .ok #[670005] -- dummy
  | .address addr => addr.resolve ctx |>.map Option.toArray

public def Chain.resolve1 (chain : Chain) (ctx : Context) : Except Error (Option Nat) :=
  chain.resolve ctx |>.map Array.back?

public def Chain.resolve2 (chain : Chain) (ctx : Context) : Except Error (Option (Nat × Nat)) :=
  chain.resolve ctx |>.map λ addrs =>
    match h : addrs.size with
    | n + 2 => .some (addrs[n], addrs[n + 1])
    | n + 1 => .some (addrs[n], addrs[n])
    | 0 => .none

end Address
