module

public import Std.Data.ByteSlice

public import Base.Ascii
public import Base.Combinator
import Base.Bool
import Base.String

namespace ByteSlice

@[inline]
public def isEmpty (s : ByteSlice) : Bool :=
  s.start == s.stop

@[inline]
public def take (n : Nat) (s : ByteSlice) : ByteSlice :=
  s[*...n]

@[inline]
public def drop (n : Nat) (s : ByteSlice) : ByteSlice :=
  s[n...*]

@[inline]
public def pop (s : ByteSlice) : ByteSlice :=
  s.take (s.size - 1)

@[inline]
public def popFront (s : ByteSlice) : ByteSlice :=
  s.drop 1

@[inline]
public def front? (s : ByteSlice) : Option UInt8 :=
  s[0]?

@[inline]
public def back? (s : ByteSlice) : Option UInt8 :=
  match h : s.size with
  | 0 => none
  | n + 1 => some s[n]

public theorem size_take (n : Nat) (s : ByteSlice) : (s.take n).size = min n s.size :=
  sorry

public theorem size_drop (n : Nat) (s : ByteSlice) : (s.drop n).size = s.size - n :=
  sorry

public theorem size_ne_zero_of_front?_eq_some {s : ByteSlice} {b : UInt8}
    (h : s.front? = some b) : s.size ≠ 0 :=
  sorry

public partial def foldl {α : Type u} (f : α → UInt8 → α) (init : α) (s : ByteSlice) : α :=
  (s.front?.map λ b => foldl f (f init b) s.popFront) |>.getD init

public partial def any (pred : UInt8 → Bool) (s : ByteSlice) : Bool :=
  s.front?.any λ b => pred b || s.popFront.any pred

@[inline]
public def all (pred : UInt8 → Bool) (s : ByteSlice) : Bool :=
  not <| s.any (Combinator.not pred)

-- a BackwardPattern could replace the predicate someday
public def dropEndWhile (pred : UInt8 → Bool) (s : ByteSlice) : ByteSlice :=
  sorry

private partial def coTraverse (str : String.Slice) (bytes : ByteSlice) : ByteSlice × String.Slice :=
  match bytes.front?, str.front? with
  | some b, some c =>
    if c == Char.ofUInt8 b then bytes.popFront.coTraverse str.popFront else (bytes, str)
  | _, _ => (bytes, str)

@[inline]
public def startsWith (str : String.Slice) (s : ByteSlice) : Bool :=
  s.coTraverse str |>.snd.isEmpty

@[inline]
public def isString (str : String.Slice) (s : ByteSlice) : Bool :=
  let (bytes, chars) := s.coTraverse str
  bytes.isEmpty && chars.isEmpty

public instance : Coe ByteArray ByteSlice where
  coe := ByteArray.toByteSlice

end ByteSlice

public def ByteArray.ofStringIfAscii? (str : String) : Option ByteArray :=
  if str.all (λ (c : Char) => c.toNat < 128) then some str.toUTF8 else none
