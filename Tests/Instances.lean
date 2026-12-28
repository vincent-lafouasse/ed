-- Written by Claude.

module

public import Ed.Command
import all Ed.Address
import all Ed.Command
import Tests.Parser

instance : Coe String ByteArray where
  coe := String.toUTF8

instance : Coe Char UInt8 where
  coe := Char.toUInt8

deriving instance BEq for Address.ParseError
deriving instance DecidableEq for Command.Kind
deriving instance BEq for Command.Suffix
deriving instance BEq for SearchDirection
deriving instance BEq for Address
deriving instance BEq for Address.Separator
deriving instance BEq for Address.Chain

instance (kind : Command.ArgumentKind) : BEq kind.Type :=
  match kind with
  | .none | .file | .mark | .count | .destination | .regex | .shell => inferInstance

deriving instance BEq for Command.Raw
deriving instance BEq for Command
deriving instance BEq for Command.Error

def showMark (mark : UInt8) : String :=
  showBytes (ByteArray.mk #[mark])

def Address.toString (addr : Address) : String :=
  match addr with
  | .implied => "implied"
  | .current => "current"
  | .last => "last"
  | .absolute n => s!"line {n}"
  | .search dir re =>
    let direction := if dir == .forward then "next" else "previous"
    let regex := if re.isEmpty then "the last regex" else s!"`{showBytes re}`"
    s!"{direction} match of {regex}"
  | .offset base n => s!"{base.toString} {if n < 0 then "-" else "+"} {n.natAbs}"
  | .marked mark => s!"mark {showMark mark}"

instance : ToString Address where
  toString := Address.toString

instance : ToString Address.ParseError where
  toString err :=
    match err with
    | .invalidMark mark => s!"invalid mark `{showMark mark}`"
    | .absentMark => "absent mark"
    | .unimplementedSearch => "searches are not implemented"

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

instance : ToString Address.Context where
  toString context :=
    let marks := context.marks.map λ (mark, line) => s!", '{Char.ofUInt8 mark} is line {line}"
    s!"on line {context.currentLine} of {context.lastLine}{String.join marks}"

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
    | .scroll => "scroll"
    | .lineNumber => "line number"
    | .shell => "shell"
    | .null => "null"

instance : ToString Command.Suffix where
  toString suffix :=
    match suffix with
    | .print => "print"
    | .list => "list"
    | .number => "number"

def showArgument (kind : Command.ArgumentKind) (argument : kind.Type) : String :=
  match kind with
  | .none => ""
  | .file => (argument.map System.FilePath.toString).getD ""
  | .mark => showMark argument
  | .count => (argument.map ToString.toString).getD ""
  | .destination => argument.toString
  | .regex => showBytes argument
  | .shell => argument

instance : ToString Command.Raw where
  toString raw :=
    let argument := showArgument _ raw.argument
    let argument := if argument.isEmpty then "" else s!", argument: `{argument}`"
    let suffix := if let some suffix := raw.suffix then s!", suffix: {suffix}" else ""
    s!"kind: {raw.kind}, addresses: {raw.addrs}{argument}{suffix}"

def withSuffix (description : String) (suffix : Option Command.Suffix) : String :=
  if let some suffix := suffix then s!"{description}, suffix: {suffix}" else description

def describeFile (file : Option System.FilePath) : String :=
  if let some file := file then s!"`{file}`" else "the remembered file"

instance : ToString Command where
  toString cmd :=
    match cmd with
    | .append suffix line => withSuffix s!"append after line {line}" suffix
    | .change suffix first last => withSuffix s!"change lines {first} to {last}" suffix
    | .delete suffix first last => withSuffix s!"delete lines {first} to {last}" suffix
    | .edit file => s!"edit {describeFile file}"
    | .forceEdit file => s!"force edit {describeFile file}"
    | .filename file => s!"filename {describeFile file}"
    | .global argument first last => s!"global `{showBytes argument}` on lines {first} to {last}"
    | .interactiveGlobal argument first last =>
      s!"interactive global `{showBytes argument}` on lines {first} to {last}"
    | .help suffix => withSuffix "help" suffix
    | .helpMode suffix => withSuffix "toggle help mode" suffix
    | .insert suffix line => withSuffix s!"insert before line {line}" suffix
    | .join suffix first last => withSuffix s!"join lines {first} to {last}" suffix
    | .mark name suffix line => withSuffix s!"mark line {line} as `{showMark name}`" suffix
    | .list suffix first last => withSuffix s!"list lines {first} to {last}" suffix
    | .move destination suffix first last =>
      withSuffix s!"move lines {first} to {last} after line {destination}" suffix
    | .number suffix first last => withSuffix s!"number lines {first} to {last}" suffix
    | .print suffix first last => withSuffix s!"print lines {first} to {last}" suffix
    | .promptMode suffix => withSuffix "toggle prompt" suffix
    | .quit => "quit"
    | .forceQuit => "force quit"
    | .read file line => s!"read {describeFile file} after line {line}"
    | .substitute argument first last =>
      s!"substitute `{showBytes argument}` on lines {first} to {last}"
    | .copy destination suffix first last =>
      withSuffix s!"copy lines {first} to {last} after line {destination}" suffix
    | .undo suffix => withSuffix "undo" suffix
    | .globalNonMatched argument first last =>
      s!"global non matched `{showBytes argument}` on lines {first} to {last}"
    | .interactiveGlobalNonMatched argument first last =>
      s!"interactive global non matched `{showBytes argument}` on lines {first} to {last}"
    | .write file first last => s!"write lines {first} to {last} to {describeFile file}"
    | .scroll none suffix line => withSuffix s!"scroll a screenful from line {line}" suffix
    | .scroll (some count) suffix line =>
      withSuffix s!"scroll {count} lines from line {line}" suffix
    | .lineNumber suffix line => withSuffix s!"print the number of line {line}" suffix
    | .shell command => s!"run `{command}`"
    | .null line => s!"print line {line} and move there"

instance : ToString Command.Error where
  toString err :=
    match err with
    | .ofAddrError err => s!"{err}"
    | .unexpectedNumAddresses nAddr => s!"unexpected number of addresses: {nAddr}"
    | .unknownMark mark => s!"mark `{showMark mark}` is not set"
    | .lineOutOfRange line => s!"line {line} is out of range"
    | .backwardsRange first last => s!"range goes backwards, from {first} to {last}"
    | .invalidArgument argument => s!"invalid argument `{showBytes argument}`"
    | .destinationInsideRange line => s!"destination {line} is inside the range"
    | .unknownCommand input => s!"unknown command `{showBytes input}`"
