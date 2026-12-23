module

import all Ed.Address
import all Tests.Instances
import Tests.Parser

namespace Tests

def symbolsAndMarks := parserSuite (withRest Address.parse) [
  ("", .ok (.implied, "")),
  ("p", .ok (.implied, "p")),
  (",", .ok (.implied, ",")),
  (".", .ok (.current, "")),
  (".p", .ok (.current, "p")),
  ("$", .ok (.last, "")),
  ("$,.", .ok (.last, ",.")),
  ("'a", .ok (.marked 'a', "")),
  ("'zp", .ok (.marked 'z', "p")),
  ("'pp", .ok (.marked 'p', "p")),
  ("'ab", .ok (.marked 'a', "b")),
  ("..", .ok (.current, ".")),
  ("''", .error (.invalidMark '\'')),
  ("' a", .error (.invalidMark ' ')),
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
  (".,$p", .ok (.chained .current .comma (.address .last), "p")),
  (".;", .ok (.chained .current .semicolon (.address .implied), "")),
  (",'a", .ok (.chained .implied .comma (.address (.marked 'a')), "")),
  (".;$,'b", .ok (.chained .current .semicolon (.chained .last .comma (.address (.marked 'b'))), "")),
  (",.", .ok (.chained .implied .comma (.address .current), "")),
  (",;", .ok (.chained .implied .comma (.chained .implied .semicolon (.address .implied)), "")),
  ("'a,'bp", .ok (.chained (.marked 'a') .comma (.address (.marked 'b')), "p")),
  (".,z", .ok (.chained .current .comma (.address .implied), "z")),
  ("',$", .error (.invalidMark ',')),
  (".,'", .error .absentMark),
  (".,'A", .error (.invalidMark 'A')),
  (".,'A,$", .error (.invalidMark 'A')),
  ("'A,'", .error (.invalidMark 'A'))]

def addresses (table : List (String × Address × String)) :=
  parserSuite (withRest Address.parse) (table.map λ (input, result) => (input, .ok result))

def lineNumbers :=
  addresses
    [("1", .absolute 1, ""),
      ("12p", .absolute 12, "p"),
      ("1,2p", .absolute 1, ",2p"),
      ("0", .absolute 0, ""),
      ("007p", .absolute 7, "p"),
      ("1;", .absolute 1, ";"),
      ("99999999999999999999", .absolute 99999999999999999999, "")]

def offsets :=
  addresses
    [("+", .offset .current 1, ""),
      ("-p", .offset .current (-1), "p"),
      ("+3p", .offset .current 3, "p"),
      ("--p", .offset (.offset .current (-1)) (-1), "p"),
      (".+1p", .offset .current 1, "p"),
      ("$-2,$p", .offset .last (-2), ",$p"),
      ("'a+2p", .offset (.marked 'a') 2, "p"),
      ("-", .offset .current (-1), ""),
      ("-12", .offset .current (-12), ""),
      ("+0", .offset .current 0, ""),
      ("$-", .offset .last (-1), ""),
      ("5-3p", .offset (.absolute 5) (-3), "p"),
      (".5p", .offset .current 5, "p"),
      ("+-", .offset (.offset .current 1) (-1), ""),
      ("+2-1p", .offset (.offset .current 2) (-1), "p"),
      ("+,$p", .offset .current 1, ",$p")]

def searches :=
  addresses
    [("/re/p", .search .forward "re", "p"),
      ("?re?p", .search .backward "re", "p"),
      ("//p", .search .forward "", "p"),
      ("??p", .search .backward "", "p"),
      ("/re/", .search .forward "re", ""),
      (" /re/", .search .forward "re", ""),
      ("/a b/p", .search .forward "a b", "p"),
      ("/p/p", .search .forward "p", "p"),
      ("/1/", .search .forward "1", ""),
      ("/a/,/b/p", .search .forward "a", ",/b/p")]

def delimitersInsideSearches :=
  addresses
    [("/a\\/b/p", .search .forward "a/b", "p"),
      ("?a\\?b?p", .search .backward "a?b", "p"),
      ("/[/]/p", .search .forward "[/]", "p"),
      ("/a,b/p", .search .forward "a,b", "p"),
      ("/a;b/p", .search .forward "a;b", "p"),
      ("/a?b/p", .search .forward "a?b", "p"),
      ("?a/b?p", .search .backward "a/b", "p"),
      ("/a\\.b/p", .search .forward "a\\.b", "p"),
      ("/a\\\\/p", .search .forward "a\\\\", "p"),
      ("/\\[/p", .search .forward "\\[", "p"),
      ("/[^/]/p", .search .forward "[^/]", "p"),
      ("/[]/]/p", .search .forward "[]/]", "p"),
      ("/[\\/]/p", .search .forward "[\\/]", "p")]

def unclosedSearches :=
  addresses
    [("/re", .search .forward "re", ""),
      ("?re", .search .backward "re", ""),
      ("/rep", .search .forward "rep", ""),
      ("/a,b", .search .forward "a,b", ""),
      ("/a\\/b", .search .forward "a/b", "")]

def chains (table : List (String × Address.Chain × String)) :=
  parserSuite (withRest Address.Chain.parse) (table.map λ (input, result) => (input, .ok result))

def addressPairs :=
  chains
    [("1,2p", .chained (.absolute 1) .comma (.address (.absolute 2)), "p"),
      ("1;$p", .chained (.absolute 1) .semicolon (.address .last), "p"),
      ("$-2,$p", .chained (.offset .last (-2)) .comma (.address .last), "p"),
      ("1,", .chained (.absolute 1) .comma (.address .implied), ""),
      (",1", .chained .implied .comma (.address (.absolute 1)), ""),
      ("-2,+2p",
        .chained (.offset .current (-2)) .comma (.address (.offset .current 2)), "p"),
      ("+,+", .chained (.offset .current 1) .comma (.address (.offset .current 1)), "")]

def moreThanTwoAddresses :=
  chains
    [(",,p", .chained .implied .comma (.chained .implied .comma (.address .implied)), "p"),
      ("1,2,3p",
        .chained (.absolute 1) .comma (.chained (.absolute 2) .comma (.address (.absolute 3))),
        "p"),
      ("1,2;3p",
        .chained (.absolute 1) .comma (.chained (.absolute 2) .semicolon (.address (.absolute 3))),
        "p"),
      (".,.,.,$p",
        .chained .current .comma
          (.chained .current .comma (.chained .current .comma (.address .last))),
        "p")]

def blanksInAddresses :=
  addresses
    [(" .", .current, ""),
      ("  'a", .marked 'a', ""),
      ("\t$", .last, ""),
      ("  3p", .absolute 3, "p"),
      (" +3", .offset .current 3, ""),
      (". +1p", .offset .current 1, "p"),
      ("$ -2p", .offset .last (-2), "p"),
      ("1 2p", .offset (.absolute 1) 2, "p"),
      ("1 2 3p", .offset (.offset (.absolute 1) 2) 3, "p")]

def blanksAroundSeparators :=
  chains
    [(". , $", .chained .current .comma (.address .last), ""),
      (" , 'a", .chained .implied .comma (.address (.marked 'a')), ""),
      ("1 , 2", .chained (.absolute 1) .comma (.address (.absolute 2)), "")]

def searchOffsets :=
  addresses
    [("/re/+1p", .offset (.search .forward "re") 1, "p"),
      ("?re?-2p", .offset (.search .backward "re") (-2), "p")]

def searchChains :=
  chains
    [("/a/,/b/p",
        .chained (.search .forward "a") .comma (.address (.search .forward "b")), "p"),
      ("/a/;/b", .chained (.search .forward "a") .semicolon (.address (.search .forward "b")), ""),
      ("/a,b/,$p", .chained (.search .forward "a,b") .comma (.address .last), "p"),
      ("/a/;/b/;/c/p",
        .chained (.search .forward "a") .semicolon
          (.chained (.search .forward "b") .semicolon (.address (.search .forward "c"))),
        "p")]

end Tests
