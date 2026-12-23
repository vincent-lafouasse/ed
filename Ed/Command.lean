module

import Base.String

public import Ed.Address
public import Ed.State

public inductive Command.Kind where
  | print
  | null
  | quit

public inductive Command.Suffix where
  | print
  | list
  | number

public structure Command.Raw where
  kind : Kind
  addrs : Address.Chain
  suffix : Option Suffix := none

public inductive Command where
  | print (first : Nat) (last : Nat) (suffix : Option Command.Suffix)
  | null (line : Nat)
  | quit

public inductive Command.Error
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

public def Command.Raw.parse (input : String.Slice) : Except Error Raw := do
  let (addrs, input) ← Address.Chain.parse input |>.mapError .ofAddrError
  let (kind, rest) ← Kind.parse input
  if rest.isEmpty then return { kind, addrs }
  let some suffix := rest.front? >>= Suffix.parse | throw (.unknownCommand input.toString)
  unless kind.acceptsSuffix && rest.popFront.isEmpty do throw (.unknownCommand input.toString)
  pure { kind, addrs, suffix }

public def Command.Raw.resolve (context : State.Context) (raw : Raw) : Except Error Command := do
  let nAddrs := raw.addrs.length
  match raw.kind with
  -- XXX: dummy
  | .print => return .print 0 0 raw.suffix
  | .null => return .null 0
  | .quit =>
    if nAddrs != 0 then throw (.unexpectedNumAddresses nAddrs)
    return .quit
