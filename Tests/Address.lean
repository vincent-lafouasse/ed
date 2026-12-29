-- Written by Claude.

module

import all Ed.Address
import all Tests.Instances
import Tests.Parser

namespace Tests

def symbolsAndMarks := parserGroups (withRest Address.parse) [
  .basic [.look] [
    ("", .ok (.implied, "")),
    ("p", .ok (.implied, "p")),
    (",", .ok (.implied, ",")),
    (".", .ok (.current, "")),
    (".p", .ok (.current, "p")),
    ("$", .ok (.last, "")),
    ("$,.", .ok (.last, ",.")),
    ("..", .ok (.current, "."))],
  .basic [.marks] [
    ("'a", .ok (.marked 'a', "")),
    ("'zp", .ok (.marked 'z', "p")),
    ("'pp", .ok (.marked 'p', "p")),
    ("'ab", .ok (.marked 'a', "b")),
    ("'", .error .absentMark),
    ("'A", .error (.invalidMark 'A')),
    ("'1", .error (.invalidMark '1'))],
  .compliance [.marks] [
    ("''", .error (.invalidMark '\'')),
    ("' a", .error (.invalidMark ' ')),
    ("'é", .error (.invalidMark 0xc3))]]

def separators := parserGroups (withRest Address.Chain.parse) [
  .basic [.look] [
    ("", .ok (.address .implied, "")),
    ("p", .ok (.address .implied, "p")),
    (".p", .ok (.address .current, "p")),
    (",", .ok (.chained .implied .comma (.address .implied), "")),
    (";p", .ok (.chained .implied .semicolon (.address .implied), "p")),
    (".,$p", .ok (.chained .current .comma (.address .last), "p")),
    (".;", .ok (.chained .current .semicolon (.address .implied), "")),
    (",.", .ok (.chained .implied .comma (.address .current), "")),
    (".,z", .ok (.chained .current .comma (.address .implied), "z"))],
  .basic [.marks] [
    (",'a", .ok (.chained .implied .comma (.address (.marked 'a')), "")),
    ("'a,'bp", .ok (.chained (.marked 'a') .comma (.address (.marked 'b')), "p")),
    (".,'", .error .absentMark),
    (".,'A", .error (.invalidMark 'A'))],
  .compliance [.look] [
    (",;", .ok (.chained .implied .comma (.chained .implied .semicolon (.address .implied)), ""))],
  .compliance [.marks] [
    (".;$,'b",
      .ok (.chained .current .semicolon (.chained .last .comma (.address (.marked 'b'))), "")),
    ("',$", .error (.invalidMark ',')),
    (".,'A,$", .error (.invalidMark 'A')),
    ("'A,'", .error (.invalidMark 'A'))]]

def addresses (groups : List (Group (List (String × Address × String)))) :=
  parserGroups (withRest Address.parse)
    (groups.map (List.map (λ (input, result) => (input, .ok result)) <$> ·))

def lineNumbers := addresses [
  .basic [.look] [
    ("1", .absolute 1, ""),
    ("12p", .absolute 12, "p"),
    ("1,2p", .absolute 1, ",2p"),
    ("0", .absolute 0, ""),
    ("1;", .absolute 1, ";")],
  .compliance [.look] [
    ("007p", .absolute 7, "p"),
    ("99999999999999999999", .absolute 99999999999999999999, "")]]

def offsets := addresses [
  .basic [.look] [
    ("+", .offset .current 1, ""),
    ("-p", .offset .current (-1), "p"),
    ("+3p", .offset .current 3, "p"),
    ("--p", .offset (.offset .current (-1)) (-1), "p"),
    (".+1p", .offset .current 1, "p"),
    ("$-2,$p", .offset .last (-2), ",$p"),
    ("-", .offset .current (-1), ""),
    ("-12", .offset .current (-12), ""),
    ("$-", .offset .last (-1), ""),
    ("5-3p", .offset (.absolute 5) (-3), "p"),
    (".5p", .offset .current 5, "p"),
    ("+,$p", .offset .current 1, ",$p")],
  .basic [.marks] [
    ("'a+2p", .offset (.marked 'a') 2, "p")],
  .compliance [.look] [
    ("+0", .offset .current 0, ""),
    ("+-", .offset (.offset .current 1) (-1), ""),
    ("+2-1p", .offset (.offset .current 2) (-1), "p")]]

def searches := addresses [
  .basic [.regex] [
    ("/re/p", .search .forward "re", "p"),
    ("?re?p", .search .backward "re", "p"),
    ("//p", .search .forward "", "p"),
    ("??p", .search .backward "", "p"),
    ("/re/", .search .forward "re", ""),
    (" /re/", .search .forward "re", ""),
    ("/a b/p", .search .forward "a b", "p"),
    ("/p/p", .search .forward "p", "p"),
    ("/1/", .search .forward "1", ""),
    ("/a/,/b/p", .search .forward "a", ",/b/p")]]

def delimitersInsideSearches := addresses [
  .basic [.regex] [
    ("/a\\/b/p", .search .forward "a/b", "p"),
    ("/[/]/p", .search .forward "[/]", "p"),
    ("/a,b/p", .search .forward "a,b", "p"),
    ("/a;b/p", .search .forward "a;b", "p"),
    ("/a?b/p", .search .forward "a?b", "p"),
    ("?a/b?p", .search .backward "a/b", "p"),
    ("/a\\.b/p", .search .forward "a\\.b", "p")],
  .compliance [.regex] [
    ("?a\\?b?p", .search .backward "a?b", "p"),
    ("/a\\\\/p", .search .forward "a\\\\", "p"),
    ("/\\[/p", .search .forward "\\[", "p"),
    ("/[^/]/p", .search .forward "[^/]", "p"),
    ("/[]/]/p", .search .forward "[]/]", "p"),
    ("/[\\/]/p", .search .forward "[\\/]", "p")]]

def unclosedSearches := addresses [
  .basic [.regex] [
    ("/re", .search .forward "re", ""),
    ("?re", .search .backward "re", ""),
    ("/rep", .search .forward "rep", ""),
    ("/a,b", .search .forward "a,b", ""),
    ("/a\\/b", .search .forward "a/b", "")]]

def chains (groups : List (Group (List (String × Address.Chain × String)))) :=
  parserGroups (withRest Address.Chain.parse)
    (groups.map (List.map (λ (input, result) => (input, .ok result)) <$> ·))

def addressPairs := chains [
  .basic [.look] [
    ("1,2p", .chained (.absolute 1) .comma (.address (.absolute 2)), "p"),
    ("1;$p", .chained (.absolute 1) .semicolon (.address .last), "p"),
    ("$-2,$p", .chained (.offset .last (-2)) .comma (.address .last), "p"),
    ("1,", .chained (.absolute 1) .comma (.address .implied), ""),
    (",1", .chained .implied .comma (.address (.absolute 1)), ""),
    ("-2,+2p",
      .chained (.offset .current (-2)) .comma (.address (.offset .current 2)), "p"),
    ("+,+", .chained (.offset .current 1) .comma (.address (.offset .current 1)), "")]]

def moreThanTwoAddresses := chains [
  .compliance [.look] [
    (",,p", .chained .implied .comma (.chained .implied .comma (.address .implied)), "p"),
    ("1,2,3p",
      .chained (.absolute 1) .comma (.chained (.absolute 2) .comma (.address (.absolute 3))),
      "p"),
    ("1,2;3p",
      .chained (.absolute 1) .comma (.chained (.absolute 2) .semicolon (.address (.absolute 3))),
      "p"),
    (".,.,.,$p",
      .chained .current .comma
        (.chained .current .comma (.chained .current .comma (.address .last))),
      "p")]]

def blanksInAddresses := addresses [
  .basic [.look] [
    (" .", .current, ""),
    ("  3p", .absolute 3, "p"),
    (" +3", .offset .current 3, ""),
    (". +1p", .offset .current 1, "p"),
    ("$ -2p", .offset .last (-2), "p"),
    ("1 2p", .offset (.absolute 1) 2, "p")],
  .basic [.marks] [
    ("  'a", .marked 'a', "")],
  .compliance [.look] [
    ("\t$", .last, ""),
    ("1 2 3p", .offset (.offset (.absolute 1) 2) 3, "p")]]

def blanksAroundSeparators := chains [
  .basic [.look] [
    (". , $", .chained .current .comma (.address .last), ""),
    ("1 , 2", .chained (.absolute 1) .comma (.address (.absolute 2)), "")],
  .basic [.marks] [
    (" , 'a", .chained .implied .comma (.address (.marked 'a')), "")]]

def searchOffsets := addresses [
  .basic [.regex] [
    ("/re/+1p", .offset (.search .forward "re") 1, "p"),
    ("?re?-2p", .offset (.search .backward "re") (-2), "p")]]

def searchChains := chains [
  .basic [.regex] [
    ("/a/,/b/p",
      .chained (.search .forward "a") .comma (.address (.search .forward "b")), "p"),
    ("/a/;/b", .chained (.search .forward "a") .semicolon (.address (.search .forward "b")), ""),
    ("/a,b/,$p", .chained (.search .forward "a,b") .comma (.address .last), "p")],
  .compliance [.regex] [
    ("/a/;/b/;/c/p",
      .chained (.search .forward "a") .semicolon
        (.chained (.search .forward "b") .semicolon (.address (.search .forward "c"))),
      "p")]]

end Tests
