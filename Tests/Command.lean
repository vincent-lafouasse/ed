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
  ("=", .ok (.lineNumber, "")),
  ("!ls", .ok (.shell, "ls"))]

def unknownLetters := parserSuite (withRest Command.Kind.parse) [
  ("b", .error (.unknownCommand "b")),
  ("o", .error (.unknownCommand "o")),
  ("x", .error (.unknownCommand "x")),
  ("y", .error (.unknownCommand "y")),
  ("z", .error (.unknownCommand "z")),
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
  ("z", .error (.unknownCommand "z")),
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

end Tests
