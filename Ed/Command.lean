module

import Base.String

public import Ed.Address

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
  | lineNumber
  | shell
  | null

public inductive Command.Suffix where
  | print
  | list
  | number

public structure Command.Raw where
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
  | some '=' => pure (lineNumber, input.popFront)
  | some '!' => pure (shell, input.popFront)
  | _ => throw (.unknownCommand input.toString)

def Command.Kind.acceptsSuffix (kind : Kind) : Bool :=
  match kind with
  | .edit | .forceEdit | .filename | .quit | .forceQuit | .read | .write | .shell | .null => false
  | _ => true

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

public def Command.Raw.resolve (context : Address.Context) (raw : Raw) : Except Error Command := do
  let nAddrs := raw.addrs.length
  match raw.kind with
  -- XXX: dummy
  | .print => return .print 0 0 raw.suffix
  | .null => return .null 0
  | .quit =>
    if nAddrs != 0 then throw (.unexpectedNumAddresses nAddrs)
    return .quit
  | kind => throw (.unimplemented kind)
