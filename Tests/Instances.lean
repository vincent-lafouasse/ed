module

import all Ed.Entry

deriving instance BEq for Address.ParseError

deriving instance BEq for Command.Kind

deriving instance BEq for Command.Suffix

deriving instance BEq for Command.Raw

deriving instance BEq for Command

deriving instance BEq for Command.Error

def SearchDirection.delimiter (dir : SearchDirection) : String :=
  match dir with
  | .forward => "/"
  | .backward => "?"

def Address.toString (addr : Address) : String :=
  match addr with
  | .implied => "_"
  | .current => "."
  | .last => "$"
  | .absolute n => s!"{n}"
  | .search dir re => s!"{dir.delimiter}{re}{dir.delimiter}"
  | .offset base n => s!"{base.toString}{if n < 0 then "" else "+"}{n}"
  | .marked mark => s!"'{mark}"

instance : ToString Address where
  toString := Address.toString

instance : ToString Address.ParseError where
  toString err :=
    match err with
    | .invalidMark mark => s!"invalid mark {mark.quote}"
    | .absentMark => "absent mark"

instance : ToString Address.Separator where
  toString sep :=
    match sep with
    | .comma => ","
    | .semicolon => ";"

def Address.Chain.toString (chain : Address.Chain) : String :=
  match chain with
  | .address addr => s!"{addr}"
  | .chained addr sep rest => s!"{addr}{sep}{rest.toString}"

instance : ToString Address.Chain where
  toString := Address.Chain.toString

instance : ToString Command.Kind where
  toString kind :=
    match kind with
    | .print => "print"
    | .null => "null"
    | .quit => "quit"

instance : ToString Command.Suffix where
  toString suffix :=
    match suffix with
    | .print => "print"
    | .list => "list"
    | .number => "number"

instance : ToString Command.Raw where
  toString raw :=
    match raw.suffix with
    | none => s!"{raw.kind} {raw.addrs}"
    | some suffix => s!"{raw.kind} {raw.addrs} then {suffix}"

instance : ToString Command where
  toString cmd :=
    match cmd with
    | .print addrs => s!"print {addrs}"
    | .null addrs => s!"null {addrs}"
    | .quit => "quit"

instance : ToString Command.Error where
  toString err :=
    match err with
    | .ofAddrError err => s!"{err}"
    | .unexpectedNumAddresses nAddr => s!"unexpected number of addresses: {nAddr}"
    | .unknownCommand input => s!"unknown command {input.quote}"
