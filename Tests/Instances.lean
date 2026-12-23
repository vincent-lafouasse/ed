module

public import Ed.Address
public import Ed.Command

deriving instance BEq for Address.ParseError
deriving instance BEq for Command.Kind
deriving instance BEq for Command.Suffix
deriving instance BEq for Command.Raw
deriving instance BEq for Command
deriving instance BEq for Command.Error

def Address.toString (addr : Address) : String :=
  match addr with
  | .implied => "implied"
  | .current => "current"
  | .last => "last"
  | .absolute n => s!"line {n}"
  | .search .forward "" => "next match of the last regex"
  | .search .backward "" => "previous match of the last regex"
  | .search .forward re => s!"next match of `{re}`"
  | .search .backward re => s!"previous match of `{re}`"
  | .offset base n => s!"{base.toString} {if n < 0 then "-" else "+"} {n.natAbs}"
  | .marked mark => s!"mark {mark}"

instance : ToString Address where
  toString := Address.toString

instance : ToString Address.ParseError where
  toString err :=
    match err with
    | .invalidMark mark => s!"invalid mark `{mark}`"
    | .absentMark => "absent mark"

instance : ToString Address.Separator where
  toString sep :=
    match sep with
    | .comma => ","
    | .semicolon => ";"

def Address.Chain.toString (chain : Address.Chain) : String :=
  match chain with
  | .address addr => s!"{addr}"
  | .chained addr sep rest => s!"{addr}{sep} {rest.toString}"

instance : ToString Address.Chain where
  toString chain := s!"[{chain.toString}]"

instance : ToString Command.Kind where
  toString kind :=
    match kind with
    | .append => "append"
    | .change => "change"
    | .delete => "delete"
    | .edit => "edit"
    | .forceEdit => "force edit"
    | .filename => "filename"
    | .global => "global"
    | .interactiveGlobal => "interactive global"
    | .help => "help"
    | .helpMode => "help mode"
    | .insert => "insert"
    | .join => "join"
    | .mark => "mark"
    | .list => "list"
    | .move => "move"
    | .number => "number"
    | .print => "print"
    | .promptMode => "prompt mode"
    | .quit => "quit"
    | .forceQuit => "force quit"
    | .read => "read"
    | .substitute => "substitute"
    | .copy => "copy"
    | .undo => "undo"
    | .globalNonMatched => "global non matched"
    | .interactiveGlobalNonMatched => "interactive global non matched"
    | .write => "write"
    | .lineNumber => "line number"
    | .shell => "shell"
    | .null => "null"

instance : ToString Command.Suffix where
  toString suffix :=
    match suffix with
    | .print => "print"
    | .list => "list"
    | .number => "number"

instance : ToString Command.Raw where
  toString raw :=
    let argument := if raw.argument.isEmpty then "" else s!", argument: `{raw.argument}`"
    let suffix := if let some suffix := raw.suffix then s!", suffix: {suffix}" else ""
    s!"kind: {raw.kind}, addresses: {raw.addrs}{argument}{suffix}"

instance : ToString Command where
  toString cmd :=
    match cmd with
    | .print first last none => s!"print lines {first} to {last}"
    | .print first last (some suffix) => s!"print lines {first} to {last}, suffix: {suffix}"
    | .null line => s!"print line {line} and move there"
    | .quit => "quit"

instance : ToString Command.Error where
  toString err :=
    match err with
    | .ofAddrError err => s!"{err}"
    | .unexpectedNumAddresses nAddr => s!"unexpected number of addresses: {nAddr}"
    | .unsetMark mark => s!"mark `{mark}` is not set"
    | .lineOutOfRange line => s!"line {line} is out of range"
    | .backwardsRange first last => s!"range goes backwards, from {first} to {last}"
    | .unimplemented kind => s!"`{kind}` is not implemented"
    | .unknownCommand input => s!"unknown command `{input}`"
