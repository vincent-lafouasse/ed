module

import all Ed.Entry
import all Tests.Instances
import Tests.Parser

namespace Tests

def symbolsAndMarks := parserSuite (withRest Address.parse) [
  ("", .ok (.implied, "")),
  ("p", .ok (.implied, "p")),
  (",", .ok (.implied, ",")),
  (".", .ok (.current, "")),
  (" .", .ok (.current, "")),
  (".p", .ok (.current, "p")),
  ("$", .ok (.last, "")),
  ("$,.", .ok (.last, ",.")),
  ("'a", .ok (.marked 'a', "")),
  ("  'a", .ok (.marked 'a', "")),
  ("'zp", .ok (.marked 'z', "p")),
  ("'", .error .absentMark),
  ("'A", .error (.invalidMark 'A')),
  ("'1", .error (.invalidMark '1')),
  ("'é", .error (.invalidMark 'é'))]

def separators := parserSuite (withRest Address.Chain.parse) [
  ("", .ok (.address .implied, "")),
  ("p", .ok (.address .implied, "p")),
  (".p", .ok (.address .current, "p")),
  (",", .ok (.chained .implied .comma (.address .implied), "")),
  (";p", .ok (.chained .implied .semicolon (.address .implied), "p")),
  (". , $", .ok (.chained .current .comma (.address .last), "")),
  (" , 'a", .ok (.chained .implied .comma (.address (.marked 'a')), "")),
  (".,$p", .ok (.chained .current .comma (.address .last), "p")),
  (".;", .ok (.chained .current .semicolon (.address .implied), "")),
  (",'a", .ok (.chained .implied .comma (.address (.marked 'a')), "")),
  (".;$,'b", .ok (.chained .current .semicolon (.chained .last .comma (.address (.marked 'b'))), "")),
  ("',$", .error (.invalidMark ',')),
  (".,'", .error .absentMark),
  (".,'A", .error (.invalidMark 'A'))]

def addresses (table : List (String × Address × String)) :=
  parserSuite (withRest Address.parse) (table.map λ (input, result) => (input, .ok result))

def lineNumbers :=
  addresses
    [("1", .absolute 1, ""),
      ("12p", .absolute 12, "p"),
      ("1,2p", .absolute 1, ",2p")]

def offsets :=
  addresses
    [("+", .offset .current 1, ""),
      ("-p", .offset .current (-1), "p"),
      ("+3p", .offset .current 3, "p"),
      ("--p", .offset (.offset .current (-1)) (-1), "p"),
      (".+1p", .offset .current 1, "p"),
      (". +1p", .offset .current 1, "p"),
      ("$-2,$p", .offset .last (-2), ",$p"),
      ("'a+2p", .offset (.marked 'a') 2, "p"),
      ("1 2p", .offset (.absolute 1) 2, "p"),
      ("/re/+1p", .offset (.search .forward "re") 1, "p")]

def searches :=
  addresses
    [("/re/p", .search .forward "re", "p"),
      ("?re?p", .search .backward "re", "p"),
      ("//p", .search .forward "", "p"),
      ("??p", .search .backward "", "p")]

def delimitersInsideSearches :=
  addresses
    [("/a\\/b/p", .search .forward "a/b", "p"),
      ("?a\\?b?p", .search .backward "a?b", "p"),
      ("/[/]/p", .search .forward "[/]", "p"),
      ("/a,b/p", .search .forward "a,b", "p")]

def unclosedSearches :=
  addresses
    [("/re", .search .forward "re", ""),
      ("?re", .search .backward "re", "")]

def chains (table : List (String × Address.Chain × String)) :=
  parserSuite (withRest Address.Chain.parse) (table.map λ (input, result) => (input, .ok result))

def addressPairs :=
  chains
    [("1,2p", .chained (.absolute 1) .comma (.address (.absolute 2)), "p"),
      ("1;$p", .chained (.absolute 1) .semicolon (.address .last), "p"),
      ("$-2,$p", .chained (.offset .last (-2)) .comma (.address .last), "p"),
      ("/a/,/b/p",
        .chained (.search .forward "a") .comma (.address (.search .forward "b")), "p")]

def moreThanTwoAddresses :=
  chains
    [(",,p", .chained .implied .comma (.chained .implied .comma (.address .implied)), "p"),
      ("1,2,3p",
        .chained (.absolute 1) .comma (.chained (.absolute 2) .comma (.address (.absolute 3))),
        "p")]

end Tests
