module

import all Ed.Entry
import all Tests.Instances
import Tests.Parser

namespace Tests

def parseRaw (input : String) : Except Command.Error Command.Raw :=
  Command.Raw.parse input.toSlice

def commandLetters :=
  parserSuite parseRaw
    [("", .ok { kind := .null, addrs := .address .implied }),
      ("$", .ok { kind := .null, addrs := .address .last }),
      ("p", .ok { kind := .print, addrs := .address .implied }),
      (".p", .ok { kind := .print, addrs := .address .current }),
      ("q", .ok { kind := .quit, addrs := .address .implied }),
      (".q", .ok { kind := .quit, addrs := .address .current }),
      (",", .ok { kind := .null, addrs := .chained .implied .comma (.address .implied) }),
      (",p", .ok { kind := .print, addrs := .chained .implied .comma (.address .implied) }),
      ("'p", .ok { kind := .null, addrs := .address (.marked 'p') }),
      ("'pp", .ok { kind := .print, addrs := .address (.marked 'p') }),
      ("'qq", .ok { kind := .quit, addrs := .address (.marked 'q') })]

def blanksBeforeCommandLetters :=
  parserSuite parseRaw
    [(" p", .ok { kind := .print, addrs := .address .implied }),
      (". p", .ok { kind := .print, addrs := .address .current }),
      (" q", .ok { kind := .quit, addrs := .address .implied }),
      ("\tp", .ok { kind := .print, addrs := .address .implied })]

def printSuffixes :=
  parserSuite parseRaw
    [("pp", .ok { kind := .print, addrs := .address .implied, suffix := some .print }),
      ("pl", .ok { kind := .print, addrs := .address .implied, suffix := some .list }),
      ("pn", .ok { kind := .print, addrs := .address .implied, suffix := some .number }),
      ("$pn", .ok { kind := .print, addrs := .address .last, suffix := some .number }),
      (",pl",
        .ok
          { kind := .print
            addrs := .chained .implied .comma (.address .implied)
            suffix := some .list })]

def malformedCommands :=
  parserSuite parseRaw
    [("z", .error (.unknownCommand "z")),
      (".z", .error (.unknownCommand "z")),
      ("pq", .error (.unknownCommand "pq")),
      ("qp", .error (.unknownCommand "qp")),
      ("ql", .error (.unknownCommand "ql")),
      ("p,", .error (.unknownCommand "p,")),
      ("p1", .error (.unknownCommand "p1")),
      (".,z", .error (.unknownCommand "z")),
      (".,'A", .error (.ofAddrError (.invalidMark 'A'))),
      ("..", .error (.unknownCommand ".")),
      (".$p", .error (.unknownCommand "$p")),
      ("'a'bp", .error (.unknownCommand "'bp")),
      ("'Ap", .error (.ofAddrError (.invalidMark 'A'))),
      ("'", .error (.ofAddrError .absentMark))]

def oneAddress : Address.Chain := .address .current

def twoAddresses : Address.Chain := .chained .current .comma (.address .last)

def threeAddresses : Address.Chain := .chained .current .comma twoAddresses

def addressCounts :=
  parserSuite Command.Raw.resolve
    [({ kind := .null, addrs := .address .implied }, .ok (.null (.address .implied))),
      ({ kind := .null, addrs := oneAddress }, .ok (.null oneAddress)),
      ({ kind := .null, addrs := twoAddresses }, .ok (.null twoAddresses)),
      ({ kind := .print, addrs := .address .implied }, .ok (.print (.address .implied))),
      ({ kind := .print, addrs := oneAddress }, .ok (.print oneAddress)),
      ({ kind := .print, addrs := twoAddresses }, .ok (.print twoAddresses)),
      ({ kind := .quit, addrs := .address .implied }, .ok .quit),
      ({ kind := .quit, addrs := oneAddress }, .error (.unexpectedNumAddresses 1)),
      ({ kind := .quit, addrs := twoAddresses }, .error (.unexpectedNumAddresses 2)),
      ({ kind := .quit, addrs := threeAddresses }, .error (.unexpectedNumAddresses 3))]

end Tests
