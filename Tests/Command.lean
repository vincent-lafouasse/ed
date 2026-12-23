module

import all Ed.Entry
import all Tests.Instances
import Tests.Parser

namespace Tests

def rawParse :=
  parserSuite (λ input => Command.Raw.parse input.toSlice)
    [("", .ok { kind := .null, addrs := .address .implied }),
      ("$", .ok { kind := .null, addrs := .address .last }),
      ("p", .ok { kind := .print, addrs := .address .implied }),
      (".p", .ok { kind := .print, addrs := .address .current }),
      (" p", .ok { kind := .print, addrs := .address .implied }),
      (". p", .ok { kind := .print, addrs := .address .current }),
      ("q", .ok { kind := .quit, addrs := .address .implied }),
      (".q", .ok { kind := .quit, addrs := .address .current }), ("z", .error .unknownCommand),
      (".z", .error .unknownCommand), ("'Ap", .error (.ofAddrError (.invalidMark 'A'))),
      ("'", .error (.ofAddrError .absentMark))]

def rawResolve :=
  parserSuite (λ input => Command.Raw.parse input.toSlice >>= Command.Raw.resolve)
    [("", .ok (.null (.address .implied))), ("$", .ok (.null (.address .last))),
      ("p", .ok (.print (.address .implied))),
      (",p", .ok (.print (.chained .implied .comma (.address .implied)))), ("q", .ok .quit),
      (".q", .error (.unexpectedNumAddresses 1)), (",q", .error (.unexpectedNumAddresses 2)),
      (",,q", .error (.unexpectedNumAddresses 3))]

def isValidCommand (input : String) : Bool :=
  (Command.Raw.parse input.toSlice >>= Command.Raw.resolve).isOk

def accepts (inputs : List String) :=
  parserSuite isValidCommand (inputs.map (·, true))

def rejects (inputs : List String) :=
  parserSuite isValidCommand (inputs.map (·, false))

def acceptsLineNumbers := accepts ["1", "12p", "1,2p", "1;$p"]

def acceptsOffsets :=
  accepts ["+", "-p", "+3p", "--p", ".+1p", "$-2,$p", "'a+2p", "1 2p", ". + 1p"]

def acceptsSearches :=
  accepts ["/re/p", "?re?p", "//p", "??p", "/re/+1p", "/a/,/b/p"]

def acceptsDelimitersInsideSearches :=
  accepts ["/a,b/p", "/a\\/b/p", "?a\\?b?p", "/[/]/p"]

def acceptsUnclosedSearchAtEndOfLine := accepts ["/re", "?re"]

def acceptsMoreThanTwoAddresses := accepts [",,", ",,p", "1,2,3p"]

def acceptsPrintSuffixes := accepts ["pp", "pl", "pn"]

def rejectsSuffixedQuit := rejects ["qp"]

def rejectsAddressedQuit := rejects ["1q", ",q", "/re/q"]

def rejectsMalformedCommands := rejects ["..", ".$p", "'a'bp", "'Ap", "'", "pq"]

end Tests
