-- Written by Claude.

module

import all Ed.Command
import all Tests.Instances
import Tests.Parser

namespace Tests

def parseRaw (input : String) : Except Command.Error Command.Raw :=
  Command.Raw.parse input.toSlice

def commandKinds := parserSuite (withRest Command.Kind.parse) [
  ("", .ok (.null, "")),
  ("a", .ok (.append, "")),
  ("c", .ok (.change, "")),
  ("d", .ok (.delete, "")),
  ("e file", .ok (.edit, " file")),
  ("E file", .ok (.forceEdit, " file")),
  ("f file", .ok (.filename, " file")),
  ("g/re/p", .ok (.global, "/re/p")),
  ("G/re/", .ok (.interactiveGlobal, "/re/")),
  ("h", .ok (.help, "")),
  ("H", .ok (.helpMode, "")),
  ("i", .ok (.insert, "")),
  ("j", .ok (.join, "")),
  ("kx", .ok (.mark, "x")),
  ("kp", .ok (.mark, "p")),
  ("l", .ok (.list, "")),
  ("m3", .ok (.move, "3")),
  ("n", .ok (.number, "")),
  ("p", .ok (.print, "")),
  ("P", .ok (.promptMode, "")),
  ("q", .ok (.quit, "")),
  ("Q", .ok (.forceQuit, "")),
  ("r file", .ok (.read, " file")),
  ("s/a/b/g", .ok (.substitute, "/a/b/g")),
  ("t.", .ok (.copy, ".")),
  ("u", .ok (.undo, "")),
  ("v/re/p", .ok (.globalNonMatched, "/re/p")),
  ("V/re/", .ok (.interactiveGlobalNonMatched, "/re/")),
  ("w file", .ok (.write, " file")),
  ("z", .ok (.scroll, "")),
  ("z5", .ok (.scroll, "5")),
  ("=", .ok (.lineNumber, "")),
  ("!ls", .ok (.shell, "ls"))]

def unknownLetters := parserSuite (withRest Command.Kind.parse) [
  ("b", .error (.unknownCommand "b")),
  ("o", .error (.unknownCommand "o")),
  ("x", .error (.unknownCommand "x")),
  ("y", .error (.unknownCommand "y")),
  ("A", .error (.unknownCommand "A")),
  ("D", .error (.unknownCommand "D")),
  ("W", .error (.unknownCommand "W")),
  ("1", .error (.unknownCommand "1")),
  (",", .error (.unknownCommand ",")),
  ("?", .error (.unknownCommand "?")),
  ("é", .error (.unknownCommand "é"))]

def commandLetters := parserSuite parseRaw [
  ("", .ok { kind := .null, addrs := .address .implied }),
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

def blanksBeforeCommandLetters := parserSuite parseRaw [
  (" p", .ok { kind := .print, addrs := .address .implied }),
  (". p", .ok { kind := .print, addrs := .address .current }),
  (" q", .ok { kind := .quit, addrs := .address .implied }),
  ("\tp", .ok { kind := .print, addrs := .address .implied })]

def printSuffixes := parserSuite parseRaw [
  ("pp", .ok { kind := .print, addrs := .address .implied, suffix := some .print }),
  ("pl", .ok { kind := .print, addrs := .address .implied, suffix := some .list }),
  ("pn", .ok { kind := .print, addrs := .address .implied, suffix := some .number }),
  ("$pn", .ok { kind := .print, addrs := .address .last, suffix := some .number }),
  (",pl", .ok {
    kind := .print
    addrs := .chained .implied .comma (.address .implied)
    suffix := some .list
  })]

def suffixedCommands := parserSuite parseRaw [
  ("ap", .ok { kind := .append, addrs := .address .implied, suffix := some .print }),
  ("cl", .ok { kind := .change, addrs := .address .implied, suffix := some .list }),
  ("dn", .ok { kind := .delete, addrs := .address .implied, suffix := some .number }),
  ("hp", .ok { kind := .help, addrs := .address .implied, suffix := some .print }),
  ("Hp", .ok { kind := .helpMode, addrs := .address .implied, suffix := some .print }),
  ("in", .ok { kind := .insert, addrs := .address .implied, suffix := some .number }),
  ("jp", .ok { kind := .join, addrs := .address .implied, suffix := some .print }),
  ("ln", .ok { kind := .list, addrs := .address .implied, suffix := some .number }),
  ("nl", .ok { kind := .number, addrs := .address .implied, suffix := some .list }),
  ("Pp", .ok { kind := .promptMode, addrs := .address .implied, suffix := some .print }),
  ("zn", .ok { kind := .scroll, addrs := .address .implied, suffix := some .number }),
  ("ul", .ok { kind := .undo, addrs := .address .implied, suffix := some .list }),
  ("=p", .ok { kind := .lineNumber, addrs := .address .implied, suffix := some .print })]

def refusedSuffixes := parserSuite parseRaw [
  ("ep", .error (.unknownCommand "ep")),
  ("El", .error (.unknownCommand "El")),
  ("fn", .error (.unknownCommand "fn")),
  ("ql", .error (.unknownCommand "ql")),
  ("Qp", .error (.unknownCommand "Qp")),
  ("rl", .error (.unknownCommand "rl")),
  ("wn", .error (.unknownCommand "wn"))]

def malformedCommands := parserSuite parseRaw [
  ("D", .error (.unknownCommand "D")),
  (".D", .error (.unknownCommand "D")),
  ("pq", .error (.unknownCommand "pq")),
  ("qp", .error (.unknownCommand "qp")),
  ("ql", .error (.unknownCommand "ql")),
  ("p,", .error (.unknownCommand "p,")),
  ("p1", .error (.unknownCommand "p1")),
  (".,D", .error (.unknownCommand "D")),
  (".,'A", .error (.ofAddrError (.invalidMark 'A'))),
  ("..", .error (.unknownCommand ".")),
  (".$p", .error (.unknownCommand "$p")),
  ("'a'bp", .error (.unknownCommand "'bp")),
  ("'Ap", .error (.ofAddrError (.invalidMark 'A'))),
  ("'", .error (.ofAddrError .absentMark)),
  ("dd", .error (.unknownCommand "dd")),
  ("hq", .error (.unknownCommand "hq")),
  ("ppp", .error (.unknownCommand "ppp")),
  ("d p", .error (.unknownCommand "d p")),
  ("efile", .error (.unknownCommand "efile")),
  ("rfile", .error (.unknownCommand "rfile")),
  ("wfile", .error (.unknownCommand "wfile"))]

def onLineFourOfFive : Address.Context :=
  { currentLine := 4, lastLine := 5, marks := [('a', 2), ('b', 3)] }

def emptyBuffer : Address.Context := { currentLine := 0, lastLine := 0 }

def resolves (context : Address.Context) (table : List (String × Except Command.Error Command)) :=
  parserSuite (λ input => parseRaw input >>= Command.Raw.resolve context) table

def quitAddresses := resolves onLineFourOfFive [
  ("q", .ok .quit),
  (".q", .error (.unexpectedNumAddresses 1)),
  ("1q", .error (.unexpectedNumAddresses 1)),
  ("1,2q", .error (.unexpectedNumAddresses 2)),
  (",q", .error (.unexpectedNumAddresses 2)),
  (",,q", .error (.unexpectedNumAddresses 3))]

def singleAddresses := resolves onLineFourOfFive [
  ("1p", .ok (.print 1 1 none)),
  (".p", .ok (.print 4 4 none)),
  ("$p", .ok (.print 5 5 none)),
  ("'ap", .ok (.print 2 2 none)),
  ("+p", .ok (.print 5 5 none)),
  ("-3p", .ok (.print 1 1 none)),
  ("$-2p", .ok (.print 3 3 none)),
  ("'a+2p", .ok (.print 4 4 none)),
  ("1 2p", .ok (.print 3 3 none)),
  ("2pn", .ok (.print 2 2 (some .number)))]

def commandDefaults := resolves onLineFourOfFive [
  ("p", .ok (.print 4 4 none)),
  ("pl", .ok (.print 4 4 (some .list))),
  ("", .ok (.null 5)),
  (".", .ok (.null 4)),
  ("2", .ok (.null 2))]

def ranges := resolves onLineFourOfFive [
  ("1,3p", .ok (.print 1 3 none)),
  ("2,2p", .ok (.print 2 2 none)),
  ("'a,'bp", .ok (.print 2 3 none)),
  ("-2,.p", .ok (.print 2 4 none)),
  ("1,$pn", .ok (.print 1 5 (some .number)))]

def omittedRangeSides := resolves onLineFourOfFive [
  (",p", .ok (.print 1 5 none)),
  (";p", .ok (.print 4 5 none)),
  (",3p", .ok (.print 1 3 none)),
  (";5p", .ok (.print 4 5 none)),
  ("3,p", .ok (.print 3 3 none)),
  ("3;p", .ok (.print 3 3 none))]

def semicolonMovesCurrentLine := resolves onLineFourOfFive [
  ("2,+1p", .ok (.print 2 5 none)),
  ("2;+1p", .ok (.print 2 3 none)),
  ("1;.p", .ok (.print 1 1 none)),
  ("1,.p", .ok (.print 1 4 none))]

def invalidLines := resolves onLineFourOfFive [
  ("6p", .error (.lineOutOfRange 6)),
  ("0p", .error (.lineOutOfRange 0)),
  ("0", .error (.lineOutOfRange 0)),
  ("$+1p", .error (.lineOutOfRange 6)),
  ("1-2p", .error (.lineOutOfRange (-1))),
  ("1,6p", .error (.lineOutOfRange 6)),
  ("3,1p", .error (.backwardsRange 3 1)),
  (";1p", .error (.backwardsRange 4 1)),
  ("'zp", .error (.unsetMark 'z')),
  ("$+1-1p", .ok (.print 5 5 none)),
  ("-6+3p", .ok (.print 1 1 none))]

def nullPastLastLine := resolves { currentLine := 5, lastLine := 5 } [
  ("", .error (.lineOutOfRange 6))]

def linesOfEmptyBuffer := resolves emptyBuffer [
  ("p", .error (.lineOutOfRange 0)),
  ("$p", .error (.lineOutOfRange 0)),
  ("", .error (.lineOutOfRange 1)),
  ("q", .ok .quit)]

def discardedAddresses := resolves onLineFourOfFive [
  ("1,3", .ok (.null 3)),
  (",", .ok (.null 5)),
  ("1,2,3p", .ok (.print 2 3 none)),
  ("1,2,3,4p", .ok (.print 3 4 none)),
  ("1;2;+1p", .ok (.print 2 3 none)),
  ("1,2;+1p", .ok (.print 2 3 none)),
  (",,p", .ok (.print 5 5 none)),
  ("3,,p", .ok (.print 3 3 none))]

def commandsWithoutAddresses := resolves onLineFourOfFive [
  ("h", .ok (.help none)),
  ("H", .ok (.helpMode none)),
  ("P", .ok (.promptMode none)),
  ("u", .ok (.undo none)),
  ("Q", .ok .forceQuit),
  ("e", .ok (.edit none)),
  ("E", .ok (.forceEdit none)),
  ("f", .ok (.filename none)),
  ("hn", .ok (.help (some .number))),
  ("up", .ok (.undo (some .print)))]

def defaultAddresses := resolves onLineFourOfFive [
  ("a", .ok (.append 4 none)),
  ("i", .ok (.insert 4 none)),
  ("c", .ok (.change 4 4 none)),
  ("d", .ok (.delete 4 4 none)),
  ("j", .ok (.join 4 5 none)),
  ("l", .ok (.list 4 4 none)),
  ("n", .ok (.number 4 4 none)),
  ("r", .ok (.read 5 none)),
  ("w", .ok (.write 1 5 none)),
  ("z", .ok (.scroll 5 none none)),
  ("=", .ok (.lineNumber 5 none)),
  ("dp", .ok (.delete 4 4 (some .print))),
  ("=l", .ok (.lineNumber 5 (some .list)))]

def givenAddresses := resolves onLineFourOfFive [
  ("0a", .ok (.append 0 none)),
  ("2a", .ok (.append 2 none)),
  ("$a", .ok (.append 5 none)),
  ("'ai", .ok (.insert 2 none)),
  ("1i", .ok (.insert 1 none)),
  ("2,3c", .ok (.change 2 3 none)),
  ("1d", .ok (.delete 1 1 none)),
  ("2,3d", .ok (.delete 2 3 none)),
  (",d", .ok (.delete 1 5 none)),
  (";d", .ok (.delete 4 5 none)),
  ("'a,'bd", .ok (.delete 2 3 none)),
  ("1;+1d", .ok (.delete 1 2 none)),
  ("2,3dn", .ok (.delete 2 3 (some .number))),
  ("1,3j", .ok (.join 1 3 none)),
  ("-,.l", .ok (.list 3 4 none)),
  ("2n", .ok (.number 2 2 none)),
  ("0r", .ok (.read 0 none)),
  (".r", .ok (.read 4 none)),
  ("2w", .ok (.write 2 2 none)),
  ("2,3w", .ok (.write 2 3 none)),
  (".=", .ok (.lineNumber 4 none)),
  ("'b=", .ok (.lineNumber 3 none)),
  ("0i", .ok (.insert 0 none)),
  ("0=", .ok (.lineNumber 0 none)),
  ("2c", .ok (.change 2 2 none)),
  ("3j", .ok (.join 3 3 none)),
  ("3l", .ok (.list 3 3 none)),
  ("1,2n", .ok (.number 1 2 none)),
  ("1z", .ok (.scroll 1 none none)),
  ("'az", .ok (.scroll 2 none none))]

def extraAddresses := resolves onLineFourOfFive [
  ("1,2a", .ok (.append 2 none)),
  ("9,1a", .ok (.append 1 none)),
  ("1;+1i", .ok (.insert 2 none)),
  ("1,3=", .ok (.lineNumber 3 none)),
  ("1,2r", .ok (.read 2 none)),
  ("1,2,3d", .ok (.delete 2 3 none)),
  ("9,1,2w", .ok (.write 1 2 none)),
  ("1,3i", .ok (.insert 3 none)),
  ("1,2z", .ok (.scroll 2 none none)),
  ("1,2,3c", .ok (.change 2 3 none)),
  ("1,2,4j", .ok (.join 2 4 none)),
  ("9,1,2l", .ok (.list 1 2 none)),
  ("1,2,3n", .ok (.number 2 3 none))]

def commandsOnEmptyBuffer := resolves emptyBuffer [
  ("a", .ok (.append 0 none)),
  ("0a", .ok (.append 0 none)),
  ("$a", .ok (.append 0 none)),
  ("r", .ok (.read 0 none)),
  ("=", .ok (.lineNumber 0 none)),
  ("i", .ok (.insert 0 none)),
  ("0i", .ok (.insert 0 none)),
  ("0r", .ok (.read 0 none)),
  (".=", .ok (.lineNumber 0 none)),
  ("0=", .ok (.lineNumber 0 none))]

def suffixes := resolves onLineFourOfFive [
  ("ap", .ok (.append 4 (some .print))),
  ("in", .ok (.insert 4 (some .number))),
  ("cl", .ok (.change 4 4 (some .list))),
  ("jn", .ok (.join 4 5 (some .number))),
  ("lp", .ok (.list 4 4 (some .print))),
  ("nl", .ok (.number 4 4 (some .list))),
  ("hl", .ok (.help (some .list))),
  ("Hp", .ok (.helpMode (some .print))),
  ("Pn", .ok (.promptMode (some .number))),
  ("un", .ok (.undo (some .number))),
  ("zn", .ok (.scroll 5 none (some .number)))]

def addresslessCommands := resolves onLineFourOfFive [
  ("1h", .error (.unexpectedNumAddresses 1)),
  (".H", .error (.unexpectedNumAddresses 1)),
  ("$P", .error (.unexpectedNumAddresses 1)),
  ("1u", .error (.unexpectedNumAddresses 1)),
  ("1Q", .error (.unexpectedNumAddresses 1)),
  ("1e", .error (.unexpectedNumAddresses 1)),
  ("1E", .error (.unexpectedNumAddresses 1)),
  ("1f", .error (.unexpectedNumAddresses 1)),
  ("1,2h", .error (.unexpectedNumAddresses 2)),
  ("1;2u", .error (.unexpectedNumAddresses 2)),
  ("1,$Q", .error (.unexpectedNumAddresses 2)),
  ("1,2,3H", .error (.unexpectedNumAddresses 3)),
  ("9h", .error (.unexpectedNumAddresses 1))]

def invalidSingleLines := resolves onLineFourOfFive [
  ("9a", .error (.lineOutOfRange 9)),
  ("$+1a", .error (.lineOutOfRange 6)),
  ("-9a", .error (.lineOutOfRange (-5))),
  ("'za", .error (.unsetMark 'z')),
  ("1,9a", .error (.lineOutOfRange 9)),
  ("6i", .error (.lineOutOfRange 6)),
  ("-5i", .error (.lineOutOfRange (-1))),
  ("'z=", .error (.unsetMark 'z')),
  ("6=", .error (.lineOutOfRange 6)),
  ("9r", .error (.lineOutOfRange 9)),
  ("'zr", .error (.unsetMark 'z')),
  ("0z", .error (.lineOutOfRange 0)),
  ("6z", .error (.lineOutOfRange 6)),
  ("'zi", .error (.unsetMark 'z')),
  ("'zz", .error (.unsetMark 'z')),
  ("0,9=", .error (.lineOutOfRange 9)),
  ("1,9z", .error (.lineOutOfRange 9))]

def invalidRanges := resolves onLineFourOfFive [
  ("0d", .error (.lineOutOfRange 0)),
  ("6d", .error (.lineOutOfRange 6)),
  ("0,2d", .error (.lineOutOfRange 0)),
  ("2,6d", .error (.lineOutOfRange 6)),
  ("3,1d", .error (.backwardsRange 3 1)),
  ("$,.d", .error (.backwardsRange 5 4)),
  ("'b,'ad", .error (.backwardsRange 3 2)),
  ("'z,$d", .error (.unsetMark 'z')),
  ("1,'zd", .error (.unsetMark 'z')),
  ("+2c", .error (.lineOutOfRange 6)),
  ("5,2c", .error (.backwardsRange 5 2)),
  ("0j", .error (.lineOutOfRange 0)),
  ("4,6j", .error (.lineOutOfRange 6)),
  ("3,2j", .error (.backwardsRange 3 2)),
  ("0l", .error (.lineOutOfRange 0)),
  ("2,1l", .error (.backwardsRange 2 1)),
  ("6n", .error (.lineOutOfRange 6)),
  ("5;-1n", .error (.backwardsRange 5 4)),
  ("6w", .error (.lineOutOfRange 6)),
  ("3,1w", .error (.backwardsRange 3 1)),
  ("9dp", .error (.lineOutOfRange 9)),
  ("0c", .error (.lineOutOfRange 0)),
  ("0,2c", .error (.lineOutOfRange 0)),
  ("'zc", .error (.unsetMark 'z')),
  ("1,'zj", .error (.unsetMark 'z')),
  ("'zl", .error (.unsetMark 'z')),
  ("0n", .error (.lineOutOfRange 0)),
  ("'zn", .error (.unsetMark 'z')),
  ("0w", .error (.lineOutOfRange 0)),
  ("0,2w", .error (.lineOutOfRange 0)),
  ("'zw", .error (.unsetMark 'z')),
  ("1,2,9d", .error (.lineOutOfRange 9)),
  ("9,3,1d", .error (.backwardsRange 3 1))]

def currentLineOfEmptyBuffer := resolves emptyBuffer [
  ("d", .error (.lineOutOfRange 0)),
  ("l", .error (.lineOutOfRange 0)),
  ("n", .error (.lineOutOfRange 0)),
  (".d", .error (.lineOutOfRange 0)),
  ("$l", .error (.lineOutOfRange 0)),
  ("1a", .error (.lineOutOfRange 1)),
  ("1d", .error (.lineOutOfRange 1)),
  ("c", .error (.lineOutOfRange 0)),
  ("0d", .error (.lineOutOfRange 0)),
  ("1i", .error (.lineOutOfRange 1)),
  ("1c", .error (.lineOutOfRange 1)),
  ("1l", .error (.lineOutOfRange 1)),
  ("1n", .error (.lineOutOfRange 1)),
  ("1r", .error (.lineOutOfRange 1)),
  ("z", .error (.lineOutOfRange 1)),
  ("1z", .error (.lineOutOfRange 1)),
  ("1=", .error (.lineOutOfRange 1))]

def commandArguments := parserSuite parseRaw [
  ("kx", .ok { kind := .mark, addrs := .address .implied, argument := "x" }),
  ("kp", .ok { kind := .mark, addrs := .address .implied, argument := "p" }),
  ("kn", .ok { kind := .mark, addrs := .address .implied, argument := "n" }),
  ("kxp", .ok { kind := .mark, addrs := .address .implied, argument := "x", suffix := some .print }),
  ("kpp", .ok { kind := .mark, addrs := .address .implied, argument := "p", suffix := some .print }),
  ("e file", .ok { kind := .edit, addrs := .address .implied, argument := "file" }),
  ("E file", .ok { kind := .forceEdit, addrs := .address .implied, argument := "file" }),
  ("f file", .ok { kind := .filename, addrs := .address .implied, argument := "file" }),
  ("r file", .ok { kind := .read, addrs := .address .implied, argument := "file" }),
  ("w file", .ok { kind := .write, addrs := .address .implied, argument := "file" }),
  ("w filep", .ok { kind := .write, addrs := .address .implied, argument := "filep" }),
  ("w !wc", .ok { kind := .write, addrs := .address .implied, argument := "!wc" }),
  ("r !ls -l", .ok { kind := .read, addrs := .address .implied, argument := "!ls -l" }),
  ("m3", .ok { kind := .move, addrs := .address .implied, argument := "3" }),
  ("m$", .ok { kind := .move, addrs := .address .implied, argument := "$" }),
  ("m3p", .ok { kind := .move, addrs := .address .implied, argument := "3", suffix := some .print }),
  ("t'a", .ok { kind := .copy, addrs := .address .implied, argument := "'a" }),
  ("t+1n", .ok { kind := .copy, addrs := .address .implied, argument := "+1", suffix := some .number }),
  ("tl", .ok { kind := .copy, addrs := .address .implied, suffix := some .list }),
  ("z5", .ok { kind := .scroll, addrs := .address .implied, argument := "5" }),
  ("z12n", .ok { kind := .scroll, addrs := .address .implied, argument := "12", suffix := some .number }),
  ("!ls -l", .ok { kind := .shell, addrs := .address .implied, argument := "ls -l" }),
  ("!!", .ok { kind := .shell, addrs := .address .implied, argument := "!" }),
  ("s/a/b/", .ok { kind := .substitute, addrs := .address .implied, argument := "/a/b/" }),
  ("s/a/b/g", .ok { kind := .substitute, addrs := .address .implied, argument := "/a/b/g" }),
  ("g/re/p", .ok { kind := .global, addrs := .address .implied, argument := "/re/p" }),
  ("v/re/d", .ok { kind := .globalNonMatched, addrs := .address .implied, argument := "/re/d" }),
  ("G/re/", .ok { kind := .interactiveGlobal, addrs := .address .implied, argument := "/re/" })]

def linesBeforeArguments := resolves onLineFourOfFive [
  ("1e file", .error (.unexpectedNumAddresses 1)),
  ("1E file", .error (.unexpectedNumAddresses 1)),
  ("1f file", .error (.unexpectedNumAddresses 1)),
  ("1!ls", .error (.unexpectedNumAddresses 1)),
  ("1,2!ls", .error (.unexpectedNumAddresses 2)),
  ("0kx", .error (.lineOutOfRange 0)),
  ("9kx", .error (.lineOutOfRange 9)),
  ("'zkx", .error (.unsetMark 'z')),
  ("9r file", .error (.lineOutOfRange 9)),
  ("6w file", .error (.lineOutOfRange 6)),
  ("3,1w file", .error (.backwardsRange 3 1)),
  ("0m3", .error (.lineOutOfRange 0)),
  ("6m1", .error (.lineOutOfRange 6)),
  ("3,1m5", .error (.backwardsRange 3 1)),
  ("0t3", .error (.lineOutOfRange 0)),
  ("3,1t5", .error (.backwardsRange 3 1)),
  ("6s/a/b/", .error (.lineOutOfRange 6)),
  ("3,1s/a/b/", .error (.backwardsRange 3 1)),
  ("6g/a/p", .error (.lineOutOfRange 6)),
  ("3,1v/a/p", .error (.backwardsRange 3 1)),
  ("0s/a/b/", .error (.lineOutOfRange 0)),
  ("'zs/a/b/", .error (.unsetMark 'z')),
  ("0g/a/p", .error (.lineOutOfRange 0)),
  ("'zg/a/p", .error (.unsetMark 'z')),
  ("3,1g/a/p", .error (.backwardsRange 3 1)),
  ("0G/a/", .error (.lineOutOfRange 0)),
  ("6G/a/", .error (.lineOutOfRange 6)),
  ("'zG/a/", .error (.unsetMark 'z')),
  ("3,1G/a/", .error (.backwardsRange 3 1)),
  ("0v/a/p", .error (.lineOutOfRange 0)),
  ("6v/a/p", .error (.lineOutOfRange 6)),
  ("'zv/a/p", .error (.unsetMark 'z')),
  ("0V/a/", .error (.lineOutOfRange 0)),
  ("6V/a/", .error (.lineOutOfRange 6)),
  ("'zV/a/", .error (.unsetMark 'z')),
  ("3,1V/a/", .error (.backwardsRange 3 1)),
  ("'zm1", .error (.unsetMark 'z')),
  ("'zt1", .error (.unsetMark 'z')),
  ("6t1", .error (.lineOutOfRange 6)),
  ("0w file", .error (.lineOutOfRange 0)),
  ("'zw file", .error (.unsetMark 'z')),
  ("'zr file", .error (.unsetMark 'z')),
  ("0z5", .error (.lineOutOfRange 0)),
  ("6z5", .error (.lineOutOfRange 6)),
  ("'zz5", .error (.unsetMark 'z'))]

def argumentsOnEmptyBuffer := resolves emptyBuffer [
  ("kx", .error (.lineOutOfRange 0)),
  ("m0", .error (.lineOutOfRange 0)),
  ("t0", .error (.lineOutOfRange 0)),
  ("s/a/b/", .error (.lineOutOfRange 0)),
  ("z5", .error (.lineOutOfRange 1)),
  ("r file", .ok (.read 0 (some "file"))),
  ("e file", .ok (.edit (some "file")))]

def invalidDestinations := resolves onLineFourOfFive [
  ("1m6", .error (.lineOutOfRange 6)),
  ("1m'z", .error (.unsetMark 'z')),
  ("1m-5", .error (.lineOutOfRange (-1))),
  ("1t6", .error (.lineOutOfRange 6)),
  ("1t'z", .error (.unsetMark 'z')),
  ("1,2t$+1", .error (.lineOutOfRange 6)),
  ("1,3m1", .error (.destinationInsideRange 1)),
  ("1,3m2", .error (.destinationInsideRange 2)),
  ("2,4m2", .error (.destinationInsideRange 2)),
  (",m.", .error (.destinationInsideRange 4))]

def invalidArguments := resolves onLineFourOfFive [
  ("k", .error (.invalidArgument "")),
  ("kA", .error (.invalidArgument "A")),
  ("k1", .error (.invalidArgument "1")),
  ("1kA", .error (.invalidArgument "A")),
  ("z0", .error (.invalidArgument "0")),
  ("1z0", .error (.invalidArgument "0")),
  ("1z00", .error (.invalidArgument "00")),
  ("s", .error (.invalidArgument "")),
  ("g", .error (.invalidArgument "")),
  ("G", .error (.invalidArgument "")),
  ("v", .error (.invalidArgument "")),
  ("V", .error (.invalidArgument ""))]

def fileArguments := resolves onLineFourOfFive [
  ("e file", .ok (.edit (some "file"))),
  ("E file", .ok (.forceEdit (some "file"))),
  ("f file", .ok (.filename (some "file"))),
  ("r file", .ok (.read 5 (some "file"))),
  ("0r file", .ok (.read 0 (some "file"))),
  ("w file", .ok (.write 1 5 (some "file"))),
  ("2,3w file", .ok (.write 2 3 (some "file"))),
  ("r !ls", .ok (.read 5 (some "!ls"))),
  (".w !wc -l", .ok (.write 4 4 (some "!wc -l"))),
  ("!ls -l", .ok (.shell "ls -l"))]

def markArguments := resolves onLineFourOfFive [
  ("kx", .ok (.mark 4 'x' none)),
  ("1kx", .ok (.mark 1 'x' none)),
  ("$kp", .ok (.mark 5 'p' none)),
  ("'akb", .ok (.mark 2 'b' none)),
  ("1,3kx", .ok (.mark 3 'x' none)),
  ("kxn", .ok (.mark 4 'x' (some .number)))]

def scrollCounts := resolves onLineFourOfFive [
  ("z5", .ok (.scroll 5 (some 5) none)),
  ("1z2", .ok (.scroll 1 (some 2) none)),
  (".z12", .ok (.scroll 4 (some 12) none)),
  ("1,3z2", .ok (.scroll 3 (some 2) none)),
  ("2z3n", .ok (.scroll 2 (some 3) (some .number)))]

def destinations := resolves onLineFourOfFive [
  ("m0", .ok (.move 4 4 0 none)),
  ("m$", .ok (.move 4 4 5 none)),
  ("1,2m3", .ok (.move 1 2 3 none)),
  ("1m.", .ok (.move 1 1 4 none)),
  ("1m+1", .ok (.move 1 1 5 none)),
  ("1m'b", .ok (.move 1 1 3 none)),
  ("1,2m$-1p", .ok (.move 1 2 4 (some .print))),
  ("t0", .ok (.copy 4 4 0 none)),
  ("t.", .ok (.copy 4 4 4 none)),
  ("1,3t2", .ok (.copy 1 3 2 none)),
  (",t$", .ok (.copy 1 5 5 none)),
  ("1t'an", .ok (.copy 1 1 2 (some .number))),
  ("1,3m0", .ok (.move 1 3 0 none)),
  ("1,3m3", .ok (.move 1 3 3 none)),
  ("2,4m1", .ok (.move 2 4 1 none))]

def regexArguments := resolves onLineFourOfFive [
  ("s/a/b/", .ok (.substitute 4 4 "/a/b/")),
  (",s/a/b/g", .ok (.substitute 1 5 "/a/b/g")),
  ("g/re/p", .ok (.global 1 5 "/re/p")),
  ("2,3g/re/d", .ok (.global 2 3 "/re/d")),
  ("v/re/p", .ok (.globalNonMatched 1 5 "/re/p")),
  ("G/re/", .ok (.interactiveGlobal 1 5 "/re/")),
  ("2V/re/", .ok (.interactiveGlobalNonMatched 2 2 "/re/")),
  ("1s/a/b/", .ok (.substitute 1 1 "/a/b/")),
  ("'a,'bs/a/b/", .ok (.substitute 2 3 "/a/b/")),
  ("3g/re/p", .ok (.global 3 3 "/re/p")),
  ("2,3v/re/p", .ok (.globalNonMatched 2 3 "/re/p")),
  ("2,3G/re/", .ok (.interactiveGlobal 2 3 "/re/")),
  ("V/re/", .ok (.interactiveGlobalNonMatched 1 5 "/re/"))]

end Tests
