module

import Base.Bool
import Base.Option
import Base.String

public inductive SearchDirection where
  | forward
  | backward
  deriving BEq

public inductive Address where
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

public inductive Separator
  | comma
  | semicolon
  deriving BEq

def Separator.parse (c : Char) : Option Address.Separator :=
  match c with
  | ',' => pure .comma
  | ';' => pure .semicolon
  | _ => none

public inductive Chain
  | chained (addr : Address) (sep : Separator) (rest : Chain)
  | address (addr : Address)
  deriving BEq

public def Chain.length (chain : Chain) : Nat :=
  if chain == .address .implied then 0 else go chain
where go chain :=
  match chain with
  | .address _ => 1
  | .chained _ _ rest => 1 + go rest

public partial def Chain.parse (s : String.Slice) : Except ParseError (Chain × String.Slice) := do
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
