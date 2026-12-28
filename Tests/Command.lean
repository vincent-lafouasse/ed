-- Written by Claude.

module

import all Ed.Command
import all Tests.Instances
import Tests.Parser

namespace Tests

def parseRaw (input : String) : Except Command.Error Command.Raw :=
  Command.Raw.parse input.toUTF8

def parseKind (input : My.ByteSlice) : Except Command.Error (Command.Kind × My.ByteSlice) :=
  (Command.Kind.parse input).map λ (kind, rest) => (kind, rest)

def commandKinds := parserGroups (withRest parseKind) [
  .basic [.look] [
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
    ("!ls", .ok (.shell, "ls"))]]

def unknownLetters := parserGroups (withRest parseKind) [
  .basic [.look] [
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
    ("é", .error (.unknownCommand "é"))]]

def commandLetters := parserGroups parseRaw [
  .basic [.look] [
    ("", .ok { kind := .null, addrs := .address .implied }),
    ("$", .ok { kind := .null, addrs := .address .last }),
    ("p", .ok { kind := .print, addrs := .address .implied }),
    (".p", .ok { kind := .print, addrs := .address .current }),
    ("q", .ok { kind := .quit, addrs := .address .implied }),
    (".q", .ok { kind := .quit, addrs := .address .current }),
    (",", .ok { kind := .null, addrs := .chained .implied .comma (.address .implied) }),
    (",p", .ok { kind := .print, addrs := .chained .implied .comma (.address .implied) })],
  .basic [.marks] [
    ("'p", .ok { kind := .null, addrs := .address (.marked 'p') }),
    ("'pp", .ok { kind := .print, addrs := .address (.marked 'p') }),
    ("'qq", .ok { kind := .quit, addrs := .address (.marked 'q') })]]

def blanksBeforeCommandLetters := parserGroups parseRaw [
  .basic [.look] [
    (" p", .ok { kind := .print, addrs := .address .implied }),
    (". p", .ok { kind := .print, addrs := .address .current }),
    (" q", .ok { kind := .quit, addrs := .address .implied }),
    ("\tp", .ok { kind := .print, addrs := .address .implied })]]

def printSuffixes := parserGroups parseRaw [
  .basic [.display] [
    ("pp", .ok { kind := .print, addrs := .address .implied, suffix := some .print }),
    ("pl", .ok { kind := .print, addrs := .address .implied, suffix := some .list }),
    ("pn", .ok { kind := .print, addrs := .address .implied, suffix := some .number }),
    ("$pn", .ok { kind := .print, addrs := .address .last, suffix := some .number }),
    (",pl", .ok {
      kind := .print
      addrs := .chained .implied .comma (.address .implied)
      suffix := some .list
    })]]

def suffixedCommands := parserGroups parseRaw [
  .basic [.display] [
    ("ap", .ok { kind := .append, addrs := .address .implied, suffix := some .print }),
    ("cl", .ok { kind := .change, addrs := .address .implied, suffix := some .list }),
    ("dn", .ok { kind := .delete, addrs := .address .implied, suffix := some .number }),
    ("in", .ok { kind := .insert, addrs := .address .implied, suffix := some .number }),
    ("ln", .ok { kind := .list, addrs := .address .implied, suffix := some .number }),
    ("nl", .ok { kind := .number, addrs := .address .implied, suffix := some .list }),
    ("zn", .ok {
      kind := .scroll
      addrs := .address .implied
      argument := none
      suffix := some .number
    }),
    ("=p", .ok { kind := .lineNumber, addrs := .address .implied, suffix := some .print })],
  .basic [.display, .help] [
    ("hp", .ok { kind := .help, addrs := .address .implied, suffix := some .print }),
    ("Hp", .ok { kind := .helpMode, addrs := .address .implied, suffix := some .print }),
    ("Pp", .ok { kind := .promptMode, addrs := .address .implied, suffix := some .print })],
  .basic [.display, .move] [
    ("jp", .ok { kind := .join, addrs := .address .implied, suffix := some .print })],
  .basic [.display, .undo] [
    ("ul", .ok { kind := .undo, addrs := .address .implied, suffix := some .list })]]

def refusedSuffixes := parserGroups parseRaw [
  .basic [.display] [
    ("ql", .error (.unknownCommand "ql")),
    ("wn", .error (.unknownCommand "wn"))],
  .basic [.display, .files] [
    ("ep", .error (.unknownCommand "ep"))],
  .compliance [.display] [
    ("Qp", .error (.unknownCommand "Qp"))],
  .compliance [.display, .files] [
    ("El", .error (.unknownCommand "El")),
    ("fn", .error (.unknownCommand "fn")),
    ("rl", .error (.unknownCommand "rl"))]]

def malformedCommands := parserGroups parseRaw [
  .basic [.look] [
    ("D", .error (.unknownCommand "D")),
    (".D", .error (.unknownCommand "D")),
    ("pq", .error (.unknownCommand "pq")),
    ("p1", .error (.unknownCommand "p1"))],
  .basic [.save] [
    ("wfile", .error (.unknownCommand "wfile"))],
  .basic [.display] [
    ("qp", .error (.unknownCommand "qp")),
    ("ql", .error (.unknownCommand "ql"))],
  .basic [.marks] [
    ("'Ap", .error (.ofAddrError (.invalidMark 'A'))),
    ("'", .error (.ofAddrError .absentMark))],
  .basic [.files] [
    ("efile", .error (.unknownCommand "efile")),
    ("rfile", .error (.unknownCommand "rfile"))],
  .compliance [.look] [
    ("p,", .error (.unknownCommand "p,")),
    (".,D", .error (.unknownCommand "D")),
    ("..", .error (.unknownCommand ".")),
    (".$p", .error (.unknownCommand "$p")),
    ("ppp", .error (.unknownCommand "ppp"))],
  .compliance [.change] [
    ("dd", .error (.unknownCommand "dd")),
    ("d p", .error (.unknownCommand "d p"))],
  .compliance [.help] [
    ("hq", .error (.unknownCommand "hq"))],
  .compliance [.marks] [
    (".,'A", .error (.ofAddrError (.invalidMark 'A'))),
    ("'a'bp", .error (.unknownCommand "'bp"))]]

def onLineFourOfFive : Address.Context :=
  { currentLine := 4, lastLine := 5, marks := [('a', 2), ('b', 3)] }

def emptyBuffer : Address.Context := { currentLine := 0, lastLine := 0 }

def resolves (context : Address.Context)
    (groups : List (Group (List (String × Except Command.Error Command)))) :=
  parserGroups (λ input => parseRaw input >>= Command.Raw.resolve context) groups (toString context)

def quitAddresses := resolves onLineFourOfFive [
  .basic [.look] [
    ("q", .ok .quit),
    (".q", .error (.unexpectedNumAddresses 1)),
    ("1q", .error (.unexpectedNumAddresses 1)),
    ("1,2q", .error (.unexpectedNumAddresses 2)),
    (",q", .error (.unexpectedNumAddresses 2))],
  .compliance [.look] [
    (",,q", .error (.unexpectedNumAddresses 3))]]

def singleAddresses := resolves onLineFourOfFive [
  .basic [.look] [
    ("1p", .ok (.print none 1 1)),
    (".p", .ok (.print none 4 4)),
    ("$p", .ok (.print none 5 5)),
    ("+p", .ok (.print none 5 5)),
    ("-3p", .ok (.print none 1 1)),
    ("$-2p", .ok (.print none 3 3)),
    ("1 2p", .ok (.print none 3 3))],
  .basic [.display] [
    ("2pn", .ok (.print (some .number) 2 2))],
  .basic [.marks] [
    ("'ap", .ok (.print none 2 2)),
    ("'a+2p", .ok (.print none 4 4))]]

def commandDefaults := resolves onLineFourOfFive [
  .basic [.look] [
    ("p", .ok (.print none 4 4)),
    ("", .ok (.null 5)),
    (".", .ok (.null 4)),
    ("2", .ok (.null 2))],
  .basic [.display] [
    ("pl", .ok (.print (some .list) 4 4))]]

def ranges := resolves onLineFourOfFive [
  .basic [.look] [
    ("1,3p", .ok (.print none 1 3)),
    ("2,2p", .ok (.print none 2 2)),
    ("-2,.p", .ok (.print none 2 4))],
  .basic [.display] [
    ("1,$pn", .ok (.print (some .number) 1 5))],
  .basic [.marks] [
    ("'a,'bp", .ok (.print none 2 3))]]

def omittedRangeSides := resolves onLineFourOfFive [
  .basic [.look] [
    (",p", .ok (.print none 1 5)),
    (";p", .ok (.print none 4 5)),
    (",3p", .ok (.print none 1 3)),
    (";5p", .ok (.print none 4 5)),
    ("3,p", .ok (.print none 3 3)),
    ("3;p", .ok (.print none 3 3))]]

def semicolonMovesCurrentLine := resolves onLineFourOfFive [
  .basic [.look] [
    ("2,+1p", .ok (.print none 2 5)),
    ("2;+1p", .ok (.print none 2 3)),
    ("1;.p", .ok (.print none 1 1)),
    ("1,.p", .ok (.print none 1 4))]]

def invalidLines := resolves onLineFourOfFive [
  .basic [.look] [
    ("6p", .error (.lineOutOfRange 6)),
    ("0p", .error (.lineOutOfRange 0)),
    ("0", .error (.lineOutOfRange 0)),
    ("$+1p", .error (.lineOutOfRange 6)),
    ("1,6p", .error (.lineOutOfRange 6)),
    ("3,1p", .error (.backwardsRange 3 1)),
    (";1p", .error (.backwardsRange 4 1))],
  .basic [.marks] [
    ("'zp", .error (.unknownMark 'z'))],
  .compliance [.look] [
    ("1-2p", .error (.lineOutOfRange (-1))),
    ("9;1=", .error (.lineOutOfRange 9)),
    ("-9;+1=", .error (.lineOutOfRange (-5))),
    ("$+1-1p", .ok (.print none 5 5)),
    ("-6+3p", .ok (.print none 1 1))]]

def nullPastLastLine := resolves { currentLine := 5, lastLine := 5 } [
  .basic [.look] [
    ("", .error (.lineOutOfRange 6))]]

def linesOfEmptyBuffer := resolves emptyBuffer [
  .basic [.look] [
    ("p", .error (.lineOutOfRange 0)),
    ("$p", .error (.lineOutOfRange 0)),
    ("", .error (.lineOutOfRange 1)),
    ("q", .ok .quit)]]

def discardedAddresses := resolves onLineFourOfFive [
  .basic [.look] [
    ("1,3", .ok (.null 3)),
    (",", .ok (.null 5)),
    ("1,2,3p", .ok (.print none 2 3)),
    ("1;2;+1p", .ok (.print none 2 3)),
    (",,p", .ok (.print none 5 5))],
  .compliance [.look] [
    ("1,2,3,4p", .ok (.print none 3 4)),
    ("1,2;+1p", .ok (.print none 2 3)),
    ("3,,p", .ok (.print none 3 3))]]

def commandsWithoutAddresses := resolves onLineFourOfFive [
  .basic [.look] [
    ("Q", .ok .forceQuit)],
  .basic [.help] [
    ("h", .ok (.help none)),
    ("H", .ok (.helpMode none)),
    ("P", .ok (.promptMode none))],
  .basic [.display, .help] [
    ("hn", .ok (.help (some .number)))],
  .basic [.undo] [
    ("u", .ok (.undo none))],
  .basic [.display, .undo] [
    ("up", .ok (.undo (some .print)))],
  .basic [.files] [
    ("e", .ok (.edit none)),
    ("E", .ok (.forceEdit none)),
    ("f", .ok (.filename none))]]

def defaultAddresses := resolves onLineFourOfFive [
  .basic [.look] [
    ("=", .ok (.lineNumber none 5))],
  .basic [.change] [
    ("a", .ok (.append none 4)),
    ("i", .ok (.insert none 4)),
    ("c", .ok (.change none 4 4)),
    ("d", .ok (.delete none 4 4))],
  .basic [.save] [
    ("w", .ok (.write none 1 5))],
  .basic [.display] [
    ("l", .ok (.list none 4 4)),
    ("n", .ok (.number none 4 4)),
    ("z", .ok (.scroll none none 5)),
    ("dp", .ok (.delete (some .print) 4 4)),
    ("=l", .ok (.lineNumber (some .list) 5))],
  .basic [.move] [
    ("j", .ok (.join none 4 5))],
  .basic [.files] [
    ("r", .ok (.read none 5))]]

def givenAddresses := resolves onLineFourOfFive [
  .basic [.look] [
    (".=", .ok (.lineNumber none 4)),
    ("0=", .ok (.lineNumber none 0))],
  .basic [.change] [
    ("0a", .ok (.append none 0)),
    ("2a", .ok (.append none 2)),
    ("$a", .ok (.append none 5)),
    ("1i", .ok (.insert none 1)),
    ("2,3c", .ok (.change none 2 3)),
    ("1d", .ok (.delete none 1 1)),
    ("2,3d", .ok (.delete none 2 3)),
    (",d", .ok (.delete none 1 5)),
    (";d", .ok (.delete none 4 5)),
    ("1;+1d", .ok (.delete none 1 2)),
    ("0i", .ok (.insert none 0)),
    ("2c", .ok (.change none 2 2))],
  .basic [.save] [
    ("2w", .ok (.write none 2 2)),
    ("2,3w", .ok (.write none 2 3))],
  .basic [.display] [
    ("2,3dn", .ok (.delete (some .number) 2 3)),
    ("-,.l", .ok (.list none 3 4)),
    ("2n", .ok (.number none 2 2)),
    ("3l", .ok (.list none 3 3)),
    ("1,2n", .ok (.number none 1 2)),
    ("1z", .ok (.scroll none none 1))],
  .basic [.move] [
    ("1,3j", .ok (.join none 1 3)),
    ("3j", .ok (.join none 3 3))],
  .basic [.marks] [
    ("'ai", .ok (.insert none 2)),
    ("'a,'bd", .ok (.delete none 2 3)),
    ("'b=", .ok (.lineNumber none 3))],
  .basic [.display, .marks] [
    ("'az", .ok (.scroll none none 2))],
  .basic [.files] [
    ("0r", .ok (.read none 0)),
    (".r", .ok (.read none 4))]]

def extraAddresses := resolves onLineFourOfFive [
  .basic [.look] [
    ("1,3=", .ok (.lineNumber none 3))],
  .basic [.change] [
    ("1,2a", .ok (.append none 2)),
    ("1;+1i", .ok (.insert none 2)),
    ("1,2,3d", .ok (.delete none 2 3)),
    ("1,3i", .ok (.insert none 3)),
    ("1,2,3c", .ok (.change none 2 3))],
  .basic [.display] [
    ("1,2z", .ok (.scroll none none 2)),
    ("1,2,3n", .ok (.number none 2 3))],
  .basic [.move] [
    ("1,2,4j", .ok (.join none 2 4))],
  .basic [.files] [
    ("1,2r", .ok (.read none 2))],
  .compliance [.change] [
    ("9,1a", .ok (.append none 1))],
  .compliance [.save] [
    ("9,1,2w", .ok (.write none 1 2))],
  .compliance [.display] [
    ("9,1,2l", .ok (.list none 1 2))]]

def commandsOnEmptyBuffer := resolves emptyBuffer [
  .basic [.look] [
    ("=", .ok (.lineNumber none 0)),
    (".=", .ok (.lineNumber none 0)),
    ("0=", .ok (.lineNumber none 0))],
  .basic [.change] [
    ("a", .ok (.append none 0)),
    ("0a", .ok (.append none 0)),
    ("$a", .ok (.append none 0)),
    ("i", .ok (.insert none 0)),
    ("0i", .ok (.insert none 0))],
  .basic [.save] [
    ("w", .ok (.write none 0 0)),
    ("0w", .error (.lineOutOfRange 0))],
  .basic [.global] [
    ("g/re/p", .error (.lineOutOfRange 0))],
  .basic [.files] [
    ("r", .ok (.read none 0)),
    ("0r", .ok (.read none 0))]]

def suffixes := resolves onLineFourOfFive [
  .basic [.display] [
    ("ap", .ok (.append (some .print) 4)),
    ("in", .ok (.insert (some .number) 4)),
    ("cl", .ok (.change (some .list) 4 4)),
    ("lp", .ok (.list (some .print) 4 4)),
    ("nl", .ok (.number (some .list) 4 4)),
    ("zn", .ok (.scroll none (some .number) 5))],
  .basic [.display, .help] [
    ("hl", .ok (.help (some .list))),
    ("Hp", .ok (.helpMode (some .print))),
    ("Pn", .ok (.promptMode (some .number)))],
  .basic [.display, .move] [
    ("jn", .ok (.join (some .number) 4 5))],
  .basic [.display, .undo] [
    ("un", .ok (.undo (some .number)))]]

def addresslessCommands := resolves onLineFourOfFive [
  .basic [.look] [
    ("1Q", .error (.unexpectedNumAddresses 1))],
  .basic [.help] [
    ("1h", .error (.unexpectedNumAddresses 1)),
    (".H", .error (.unexpectedNumAddresses 1)),
    ("$P", .error (.unexpectedNumAddresses 1)),
    ("1,2h", .error (.unexpectedNumAddresses 2))],
  .basic [.undo] [
    ("1u", .error (.unexpectedNumAddresses 1))],
  .basic [.files] [
    ("1e", .error (.unexpectedNumAddresses 1)),
    ("1E", .error (.unexpectedNumAddresses 1)),
    ("1f", .error (.unexpectedNumAddresses 1))],
  .compliance [.look] [
    ("1,$Q", .error (.unexpectedNumAddresses 2))],
  .compliance [.help] [
    ("1,2,3H", .error (.unexpectedNumAddresses 3)),
    ("9h", .error (.unexpectedNumAddresses 1))],
  .compliance [.undo] [
    ("1;2u", .error (.unexpectedNumAddresses 2))]]

def invalidSingleLines := resolves onLineFourOfFive [
  .basic [.look] [
    ("6=", .error (.lineOutOfRange 6))],
  .basic [.change] [
    ("9a", .error (.lineOutOfRange 9)),
    ("$+1a", .error (.lineOutOfRange 6)),
    ("6i", .error (.lineOutOfRange 6))],
  .basic [.display] [
    ("0z", .error (.lineOutOfRange 0)),
    ("6z", .error (.lineOutOfRange 6))],
  .basic [.marks] [
    ("'za", .error (.unknownMark 'z')),
    ("'z=", .error (.unknownMark 'z')),
    ("'zi", .error (.unknownMark 'z'))],
  .basic [.display, .marks] [
    ("'zz", .error (.unknownMark 'z'))],
  .basic [.files] [
    ("9r", .error (.lineOutOfRange 9))],
  .basic [.marks, .files] [
    ("'zr", .error (.unknownMark 'z'))],
  .compliance [.look] [
    ("0,9=", .error (.lineOutOfRange 9))],
  .compliance [.change] [
    ("-9a", .error (.lineOutOfRange (-5))),
    ("1,9a", .error (.lineOutOfRange 9)),
    ("-5i", .error (.lineOutOfRange (-1)))],
  .compliance [.display] [
    ("1,9z", .error (.lineOutOfRange 9))]]

def invalidRanges := resolves onLineFourOfFive [
  .basic [.change] [
    ("0d", .error (.lineOutOfRange 0)),
    ("6d", .error (.lineOutOfRange 6)),
    ("0,2d", .error (.lineOutOfRange 0)),
    ("2,6d", .error (.lineOutOfRange 6)),
    ("3,1d", .error (.backwardsRange 3 1)),
    ("+2c", .error (.lineOutOfRange 6)),
    ("5,2c", .error (.backwardsRange 5 2)),
    ("0c", .error (.lineOutOfRange 0)),
    ("0,2c", .error (.lineOutOfRange 0))],
  .basic [.save] [
    ("6w", .error (.lineOutOfRange 6)),
    ("3,1w", .error (.backwardsRange 3 1)),
    ("0w", .error (.lineOutOfRange 0)),
    ("0,2w", .error (.lineOutOfRange 0))],
  .basic [.display] [
    ("0l", .error (.lineOutOfRange 0)),
    ("2,1l", .error (.backwardsRange 2 1)),
    ("6n", .error (.lineOutOfRange 6)),
    ("9dp", .error (.lineOutOfRange 9)),
    ("0n", .error (.lineOutOfRange 0))],
  .basic [.move] [
    ("0j", .error (.lineOutOfRange 0)),
    ("4,6j", .error (.lineOutOfRange 6)),
    ("3,2j", .error (.backwardsRange 3 2))],
  .basic [.marks] [
    ("'b,'ad", .error (.backwardsRange 3 2)),
    ("'z,$d", .error (.unknownMark 'z')),
    ("1,'zd", .error (.unknownMark 'z')),
    ("'zc", .error (.unknownMark 'z')),
    ("'zw", .error (.unknownMark 'z'))],
  .basic [.move, .marks] [
    ("1,'zj", .error (.unknownMark 'z'))],
  .basic [.display, .marks] [
    ("'zl", .error (.unknownMark 'z')),
    ("'zn", .error (.unknownMark 'z'))],
  .compliance [.change] [
    ("$,.d", .error (.backwardsRange 5 4)),
    ("1,2,9d", .error (.lineOutOfRange 9)),
    ("9,3,1d", .error (.backwardsRange 3 1))],
  .compliance [.display] [
    ("5;-1n", .error (.backwardsRange 5 4))]]

def currentLineOfEmptyBuffer := resolves emptyBuffer [
  .basic [.look] [
    ("1=", .error (.lineOutOfRange 1))],
  .basic [.change] [
    ("d", .error (.lineOutOfRange 0)),
    (".d", .error (.lineOutOfRange 0)),
    ("1a", .error (.lineOutOfRange 1)),
    ("1d", .error (.lineOutOfRange 1)),
    ("c", .error (.lineOutOfRange 0)),
    ("0d", .error (.lineOutOfRange 0)),
    ("1i", .error (.lineOutOfRange 1)),
    ("1c", .error (.lineOutOfRange 1))],
  .basic [.display] [
    ("l", .error (.lineOutOfRange 0)),
    ("n", .error (.lineOutOfRange 0)),
    ("$l", .error (.lineOutOfRange 0)),
    ("1l", .error (.lineOutOfRange 1)),
    ("1n", .error (.lineOutOfRange 1)),
    ("z", .error (.lineOutOfRange 1)),
    ("1z", .error (.lineOutOfRange 1))],
  .basic [.files] [
    ("1r", .error (.lineOutOfRange 1))]]

def commandArguments := parserGroups parseRaw [
  .basic [.save] [
    ("w file", .ok { kind := .write, addrs := .address .implied, argument := "file" }),
    ("w filep", .ok { kind := .write, addrs := .address .implied, argument := "filep" })],
  .basic [.display] [
    ("z5", .ok { kind := .scroll, addrs := .address .implied, argument := some 5 }),
    ("z12n", .ok {
      kind := .scroll
      addrs := .address .implied
      argument := some 12
      suffix := some .number
    })],
  .basic [.move] [
    ("m3", .ok { kind := .move, addrs := .address .implied, argument := .absolute 3 }),
    ("m$", .ok { kind := .move, addrs := .address .implied, argument := .last })],
  .basic [.display, .move] [
    ("m3p", .ok {
      kind := .move
      addrs := .address .implied
      argument := .absolute 3
      suffix := some .print
    }),
    ("t+1n", .ok {
      kind := .copy
      addrs := .address .implied
      argument := .offset .current 1
      suffix := some .number
    }),
    ("tl", .ok {
      kind := .copy
      addrs := .address .implied
      argument := .implied
      suffix := some .list
    })],
  .basic [.marks] [
    ("kx", .ok { kind := .mark, addrs := .address .implied, argument := 'x' }),
    ("kp", .ok { kind := .mark, addrs := .address .implied, argument := 'p' }),
    ("kn", .ok { kind := .mark, addrs := .address .implied, argument := 'n' })],
  .basic [.display, .marks] [
    ("kxp", .ok {
      kind := .mark
      addrs := .address .implied
      argument := 'x'
      suffix := some .print
    }),
    ("kpp", .ok {
      kind := .mark
      addrs := .address .implied
      argument := 'p'
      suffix := some .print
    })],
  .basic [.move, .marks] [
    ("t'a", .ok { kind := .copy, addrs := .address .implied, argument := .marked 'a' })],
  .basic [.files] [
    ("e file", .ok { kind := .edit, addrs := .address .implied, argument := "file" }),
    ("E file", .ok { kind := .forceEdit, addrs := .address .implied, argument := "file" }),
    ("f file", .ok { kind := .filename, addrs := .address .implied, argument := "file" }),
    ("r file", .ok { kind := .read, addrs := .address .implied, argument := "file" })],
  .basic [.shell] [
    ("w !wc", .ok { kind := .write, addrs := .address .implied, argument := "!wc" }),
    ("r !ls -l", .ok { kind := .read, addrs := .address .implied, argument := "!ls -l" }),
    ("!ls -l", .ok { kind := .shell, addrs := .address .implied, argument := "ls -l" }),
    ("!!", .ok { kind := .shell, addrs := .address .implied, argument := "!" })],
  .basic [.substitute] [
    ("s/a/b/", .ok { kind := .substitute, addrs := .address .implied, argument := "/a/b/" }),
    ("s/a/b/g", .ok { kind := .substitute, addrs := .address .implied, argument := "/a/b/g" })],
  .basic [.global] [
    ("g/re/p", .ok { kind := .global, addrs := .address .implied, argument := "/re/p" }),
    ("v/re/d", .ok { kind := .globalNonMatched, addrs := .address .implied, argument := "/re/d" })],
  .basic [.interactive] [
    ("G/re/", .ok { kind := .interactiveGlobal, addrs := .address .implied, argument := "/re/" })]]

def linesBeforeArguments := resolves onLineFourOfFive [
  .basic [.save] [
    ("6w file", .error (.lineOutOfRange 6)),
    ("3,1w file", .error (.backwardsRange 3 1)),
    ("0w file", .error (.lineOutOfRange 0))],
  .basic [.display] [
    ("0z5", .error (.lineOutOfRange 0)),
    ("6z5", .error (.lineOutOfRange 6))],
  .basic [.move] [
    ("0m3", .error (.lineOutOfRange 0)),
    ("6m1", .error (.lineOutOfRange 6)),
    ("3,1m5", .error (.backwardsRange 3 1)),
    ("0t3", .error (.lineOutOfRange 0)),
    ("3,1t5", .error (.backwardsRange 3 1)),
    ("6t1", .error (.lineOutOfRange 6))],
  .basic [.marks] [
    ("0kx", .error (.lineOutOfRange 0)),
    ("9kx", .error (.lineOutOfRange 9)),
    ("'zkx", .error (.unknownMark 'z')),
    ("'zw file", .error (.unknownMark 'z'))],
  .basic [.move, .marks] [
    ("'zm1", .error (.unknownMark 'z')),
    ("'zt1", .error (.unknownMark 'z'))],
  .basic [.display, .marks] [
    ("'zz5", .error (.unknownMark 'z'))],
  .basic [.files] [
    ("1e file", .error (.unexpectedNumAddresses 1)),
    ("1E file", .error (.unexpectedNumAddresses 1)),
    ("1f file", .error (.unexpectedNumAddresses 1)),
    ("9r file", .error (.lineOutOfRange 9))],
  .basic [.marks, .files] [
    ("'zr file", .error (.unknownMark 'z'))],
  .basic [.shell] [
    ("1!ls", .error (.unexpectedNumAddresses 1)),
    ("1,2!ls", .error (.unexpectedNumAddresses 2))],
  .basic [.substitute] [
    ("6s/a/b/", .error (.lineOutOfRange 6)),
    ("3,1s/a/b/", .error (.backwardsRange 3 1)),
    ("0s/a/b/", .error (.lineOutOfRange 0))],
  .basic [.marks, .substitute] [
    ("'zs/a/b/", .error (.unknownMark 'z'))],
  .basic [.global] [
    ("6g/a/p", .error (.lineOutOfRange 6)),
    ("3,1v/a/p", .error (.backwardsRange 3 1)),
    ("0g/a/p", .error (.lineOutOfRange 0)),
    ("3,1g/a/p", .error (.backwardsRange 3 1)),
    ("0v/a/p", .error (.lineOutOfRange 0)),
    ("6v/a/p", .error (.lineOutOfRange 6))],
  .basic [.marks, .global] [
    ("'zg/a/p", .error (.unknownMark 'z')),
    ("'zv/a/p", .error (.unknownMark 'z'))],
  .basic [.interactive] [
    ("0G/a/", .error (.lineOutOfRange 0)),
    ("6G/a/", .error (.lineOutOfRange 6)),
    ("3,1G/a/", .error (.backwardsRange 3 1)),
    ("0V/a/", .error (.lineOutOfRange 0)),
    ("6V/a/", .error (.lineOutOfRange 6)),
    ("3,1V/a/", .error (.backwardsRange 3 1))],
  .basic [.marks, .interactive] [
    ("'zG/a/", .error (.unknownMark 'z')),
    ("'zV/a/", .error (.unknownMark 'z'))]]

def argumentsOnEmptyBuffer := resolves emptyBuffer [
  .basic [.display] [
    ("z5", .error (.lineOutOfRange 1))],
  .basic [.move] [
    ("m0", .error (.lineOutOfRange 0)),
    ("t0", .error (.lineOutOfRange 0))],
  .basic [.marks] [
    ("kx", .error (.lineOutOfRange 0))],
  .basic [.files] [
    ("r file", .ok (.read (some "file") 0)),
    ("e file", .ok (.edit (some "file")))],
  .basic [.substitute] [
    ("s/a/b/", .error (.lineOutOfRange 0))]]

def invalidDestinations := resolves onLineFourOfFive [
  .basic [.move] [
    ("1m6", .error (.lineOutOfRange 6)),
    ("1m-5", .error (.lineOutOfRange (-1))),
    ("1t6", .error (.lineOutOfRange 6)),
    ("1,2t$+1", .error (.lineOutOfRange 6)),
    ("1,3m1", .error (.destinationInsideRange 1)),
    ("1,3m2", .error (.destinationInsideRange 2)),
    ("2,4m2", .error (.destinationInsideRange 2)),
    (",m.", .error (.destinationInsideRange 4))],
  .basic [.move, .marks] [
    ("1m'z", .error (.unknownMark 'z')),
    ("1t'z", .error (.unknownMark 'z'))]]

def invalidArguments := resolves onLineFourOfFive [
  .basic [.display] [
    ("z0", .error (.invalidArgument "0")),
    ("1z0", .error (.invalidArgument "0"))],
  .basic [.marks] [
    ("k", .error (.invalidArgument "")),
    ("kA", .error (.invalidArgument "A")),
    ("k1", .error (.invalidArgument "1")),
    ("1kA", .error (.invalidArgument "A"))],
  .basic [.substitute] [
    ("s", .error (.invalidArgument ""))],
  .basic [.global] [
    ("g", .error (.invalidArgument "")),
    ("v", .error (.invalidArgument ""))],
  .basic [.interactive] [
    ("G", .error (.invalidArgument "")),
    ("V", .error (.invalidArgument ""))],
  .compliance [.display] [
    ("1z00", .error (.invalidArgument "00"))]]

def fileArguments := resolves onLineFourOfFive [
  .basic [.save] [
    ("w file", .ok (.write (some "file") 1 5)),
    ("2,3w file", .ok (.write (some "file") 2 3))],
  .basic [.files] [
    ("e file", .ok (.edit (some "file"))),
    ("E file", .ok (.forceEdit (some "file"))),
    ("f file", .ok (.filename (some "file"))),
    ("r file", .ok (.read (some "file") 5)),
    ("0r file", .ok (.read (some "file") 0))],
  .basic [.shell] [
    ("r !ls", .ok (.read (some "!ls") 5)),
    (".w !wc -l", .ok (.write (some "!wc -l") 4 4)),
    ("!ls -l", .ok (.shell "ls -l"))]]

def markArguments := resolves onLineFourOfFive [
  .basic [.marks] [
    ("kx", .ok (.mark 'x' none 4)),
    ("1kx", .ok (.mark 'x' none 1)),
    ("$kp", .ok (.mark 'p' none 5)),
    ("'akb", .ok (.mark 'b' none 2)),
    ("1,3kx", .ok (.mark 'x' none 3))],
  .basic [.display, .marks] [
    ("kxn", .ok (.mark 'x' (some .number) 4))]]

def scrollCounts := resolves onLineFourOfFive [
  .basic [.display] [
    ("z5", .ok (.scroll (some 5) none 5)),
    ("1z2", .ok (.scroll (some 2) none 1)),
    (".z12", .ok (.scroll (some 12) none 4)),
    ("1,3z2", .ok (.scroll (some 2) none 3)),
    ("2z3n", .ok (.scroll (some 3) (some .number) 2))]]

def destinations := resolves onLineFourOfFive [
  .basic [.move] [
    ("m0", .ok (.move 0 none 4 4)),
    ("m$", .ok (.move 5 none 4 4)),
    ("1,2m3", .ok (.move 3 none 1 2)),
    ("1m.", .ok (.move 4 none 1 1)),
    ("1m+1", .ok (.move 5 none 1 1)),
    ("t0", .ok (.copy 0 none 4 4)),
    ("t.", .ok (.copy 4 none 4 4)),
    ("1,3t2", .ok (.copy 2 none 1 3)),
    (",t$", .ok (.copy 5 none 1 5)),
    ("1,3m0", .ok (.move 0 none 1 3)),
    ("1,3m3", .ok (.move 3 none 1 3)),
    ("2,4m1", .ok (.move 1 none 2 4))],
  .basic [.display, .move] [
    ("1,2m$-1p", .ok (.move 4 (some .print) 1 2))],
  .basic [.move, .marks] [
    ("1m'b", .ok (.move 3 none 1 1))],
  .basic [.display, .move, .marks] [
    ("1t'an", .ok (.copy 2 (some .number) 1 1))]]

def regexArguments := resolves onLineFourOfFive [
  .basic [.substitute] [
    ("s/a/b/", .ok (.substitute "/a/b/" 4 4)),
    (",s/a/b/g", .ok (.substitute "/a/b/g" 1 5)),
    ("1s/a/b/", .ok (.substitute "/a/b/" 1 1))],
  .basic [.marks, .substitute] [
    ("'a,'bs/a/b/", .ok (.substitute "/a/b/" 2 3))],
  .basic [.global] [
    ("g/re/p", .ok (.global "/re/p" 1 5)),
    ("2,3g/re/d", .ok (.global "/re/d" 2 3)),
    ("v/re/p", .ok (.globalNonMatched "/re/p" 1 5)),
    ("3g/re/p", .ok (.global "/re/p" 3 3)),
    ("2,3v/re/p", .ok (.globalNonMatched "/re/p" 2 3))],
  .basic [.interactive] [
    ("G/re/", .ok (.interactiveGlobal "/re/" 1 5)),
    ("2V/re/", .ok (.interactiveGlobalNonMatched "/re/" 2 2)),
    ("2,3G/re/", .ok (.interactiveGlobal "/re/" 2 3)),
    ("V/re/", .ok (.interactiveGlobalNonMatched "/re/" 1 5))]]

end Tests
