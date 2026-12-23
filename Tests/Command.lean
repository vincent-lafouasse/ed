module

import all Ed.Entry
import all Tests.Instances
import Tests.Parser

namespace Tests

def parseRaw (input : String) : Except Command.Error Command.Raw :=
  Command.Raw.parse input.toSlice

def parseCommand (input : String) : Except Command.Error Command :=
  parseRaw input >>= Command.Raw.resolve

def rawParse :=
  parserSuite parseRaw
    [("", .ok { kind := .null, addrs := .address .implied }),
      ("$", .ok { kind := .null, addrs := .address .last }),
      ("p", .ok { kind := .print, addrs := .address .implied }),
      (".p", .ok { kind := .print, addrs := .address .current }),
      (" p", .ok { kind := .print, addrs := .address .implied }),
      (". p", .ok { kind := .print, addrs := .address .current }),
      ("q", .ok { kind := .quit, addrs := .address .implied }),
      (".q", .ok { kind := .quit, addrs := .address .current }), ("z", .error (.unknownCommand "z")),
      (".z", .error (.unknownCommand "z")), ("'Ap", .error (.ofAddrError (.invalidMark 'A'))),
      ("'", .error (.ofAddrError .absentMark))]

def rawResolve :=
  parserSuite parseCommand
    [("", .ok (.null (.address .implied))), ("$", .ok (.null (.address .last))),
      ("p", .ok (.print (.address .implied))),
      (",p", .ok (.print (.chained .implied .comma (.address .implied)))), ("q", .ok .quit),
      (".q", .error (.unexpectedNumAddresses 1)), (",q", .error (.unexpectedNumAddresses 2)),
      (",,q", .error (.unexpectedNumAddresses 3))]

def accepts (table : List (String × Command.Raw)) :=
  parserSuite parseRaw (table.map λ (input, raw) => (input, .ok raw))

def rejects (table : List (String × Command.Error)) :=
  parserSuite parseCommand (table.map λ (input, error) => (input, .error error))

def null (addr : Address) : Command.Raw := { kind := .null, addrs := .address addr }

def print (addr : Address) : Command.Raw := { kind := .print, addrs := .address addr }

def printRange (first : Address) (sep : Address.Separator) (second : Address) : Command.Raw :=
  { kind := .print, addrs := .chained first sep (.address second) }

def acceptsLineNumbers :=
  accepts
    [("1", null (.absolute 1)),
      ("12p", print (.absolute 12)),
      ("1,2p", printRange (.absolute 1) .comma (.absolute 2)),
      ("1;$p", printRange (.absolute 1) .semicolon .last)]

def acceptsOffsets :=
  accepts
    [("+", null (.offset .current 1)),
      ("-p", print (.offset .current (-1))),
      ("+3p", print (.offset .current 3)),
      ("--p", print (.offset (.offset .current (-1)) (-1))),
      (".+1p", print (.offset .current 1)),
      ("$-2,$p", printRange (.offset .last (-2)) .comma .last),
      ("'a+2p", print (.offset (.marked 'a') 2)),
      ("1 2p", print (.offset (.absolute 1) 2)),
      (". +1p", print (.offset .current 1))]

def acceptsSearches :=
  accepts
    [("/re/p", print (.search .forward "re")),
      ("?re?p", print (.search .backward "re")),
      ("//p", print (.search .forward "")),
      ("??p", print (.search .backward "")),
      ("/re/+1p", print (.offset (.search .forward "re") 1)),
      ("/a/,/b/p", printRange (.search .forward "a") .comma (.search .forward "b"))]

def acceptsDelimitersInsideSearches :=
  accepts
    [("/a,b/p", print (.search .forward "a,b")),
      ("/a\\/b/p", print (.search .forward "a/b")),
      ("?a\\?b?p", print (.search .backward "a?b")),
      ("/[/]/p", print (.search .forward "[/]"))]

def acceptsUnclosedSearchAtEndOfLine :=
  accepts
    [("/re", null (.search .forward "re")),
      ("?re", null (.search .backward "re"))]

def acceptsMoreThanTwoAddresses :=
  accepts
    [(",,",
        { kind := .null
          addrs := .chained .implied .comma (.chained .implied .comma (.address .implied)) }),
      (",,p",
        { kind := .print
          addrs := .chained .implied .comma (.chained .implied .comma (.address .implied)) }),
      ("1,2,3p",
        { kind := .print
          addrs :=
            .chained (.absolute 1) .comma
              (.chained (.absolute 2) .comma (.address (.absolute 3))) })]

def acceptsPrintSuffixes :=
  accepts
    [("pp", { print .implied with suffix := some .print }),
      ("pl", { print .implied with suffix := some .list }),
      ("pn", { print .implied with suffix := some .number })]

def rejectsSuffixedQuit := rejects [("qp", .unknownCommand "qp")]

def rejectsAddressedQuit :=
  rejects
    [("1q", .unexpectedNumAddresses 1),
      (",q", .unexpectedNumAddresses 2),
      ("/re/q", .unexpectedNumAddresses 1)]

def rejectsMalformedCommands :=
  rejects
    [("..", .unknownCommand "."),
      (".$p", .unknownCommand "$p"),
      ("'a'bp", .unknownCommand "'bp"),
      ("'Ap", .ofAddrError (.invalidMark 'A')),
      ("'", .ofAddrError .absentMark),
      ("pq", .unknownCommand "pq")]

end Tests
