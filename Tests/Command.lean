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

/-- Whether a line is a valid command per POSIX, however it ends up represented. -/
def accepts :=
  parserSuite (λ input => (Command.Raw.parse input.toSlice >>= Command.Raw.resolve).isOk)
    [
      -- line numbers
      ("1", true), ("12p", true), ("1,2p", true), ("1;$p", true),
      -- offsets, on their own or after any address
      ("+", true), ("-p", true), ("+3p", true), ("--p", true), (".+1p", true), ("$-2,$p", true),
      ("'a+2p", true), ("1 2p", true), (". + 1p", true),
      -- searches
      ("/re/p", true), ("?re?p", true), ("//p", true), ("??p", true), ("/re/+1p", true),
      ("/a/,/b/p", true), ("/a,b/p", true), ("/a\\/b/p", true), ("?a\\?b?p", true),
      ("/[/]/p", true),
      -- the closing delimiter can be omitted at the end of the line
      ("/re", true), ("?re", true),
      -- extra addresses are evaluated then discarded
      (",,", true), (",,p", true), ("1,2,3p", true),
      -- p, l and n are suffixes, but not for q
      ("pp", true), ("pl", true), ("pn", true), ("qp", false),
      -- q takes no address
      ("1q", false), (",q", false), ("/re/q", false),
      -- malformed
      ("..", false), (".$p", false), ("'a'bp", false), ("'Ap", false), ("'", false), ("pq", false)]

end Tests
