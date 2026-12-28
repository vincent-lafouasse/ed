-- Written by Claude.

module

public import Tests.Integration.Session

namespace Sessions

public def startAndQuit : List (Group (List Session)) := [
  .basic [.look] [
    { commands := [] },
    { commands := ["q"] },
    { commands := ["Q"] },
    { options := [], commands := ["q"], prints := ["14"] },
    { file := [], options := [], commands := ["q"], prints := ["0"] },
    { options := ["-s", "-p", "> "], commands := ["q"], prints := ["> "], endsAtPrompt := true },
    { operands := [], commands := ["="], prints := ["0"] },
    {
      setup := "mv file 'a b'"
      operands := ["a b"]
      commands := [",p"]
      prints := ["one", "two", "three"]
      leavesNothing := true
    },
    { options := ["-p", "> ", "-s"], commands := ["q"], prints := ["> "], endsAtPrompt := true },
    { setup := "rm file", commands := ["Q"], leavesNothing := true, diagnoses := true }],
  .basic [.save] [
    {
      setup := "rm file"
      commands := ["a", "x", ".", "w", "q"]
      leaves := ["x"]
      diagnoses := true
    }],
  .compliance [.look] [
    { options := ["-s", "--"], commands := [",p"], prints := ["one", "two", "three"] },
    {
      setup := "mv file ./-s"
      options := []
      operands := ["--", "-s"]
      commands := [",p"]
      filter := "tail -n +2"
      prints := ["one", "two", "three"]
      leavesNothing := true
    },
    {
      setup := "rm file && mkdir file"
      commands := ["=", "Q"]
      prints := ["0"]
      leavesIn := "nothing"
      leavesNothing := true
      diagnoses := true
      succeeds := false
    }]]

public def printing : List (Group (List Session)) := [
  .basic [.look] [
    { commands := ["p"], prints := ["three"] },
    { commands := [",p"], prints := ["one", "two", "three"] },
    { commands := ["2p"], prints := ["two"] },
    { commands := ["1,2p"], prints := ["one", "two"] },
    { commands := ["2", "p"], prints := ["two", "two"] },
    { commands := ["1", ""], prints := ["one", "two"] },
    { commands := ["2", ";p"], prints := ["two", "two", "three"] },
    { commands := ["1;+1p"], prints := ["one", "two"] },
    { commands := ["1p", "+p", "-p"], prints := ["one", "two", "one"] },
    { commands := ["3,1,2p"], prints := ["one", "two"] },
    { file := ["one", "", "three"], commands := [",p"], prints := ["one", "", "three"] },
    { file := ["é"], commands := ["p"], prints := ["é"] },
    { commands := ["1 +1p"], prints := ["two"] },
    { commands := [" 1 , 2 p"], prints := ["one", "two"] },
    { commands := ["2,p"], prints := ["two"] },
    { commands := [",2p"], prints := ["one", "two"] },
    { commands := ["1", ";p"], prints := ["one", "one", "two", "three"] }],
  .basic [.display] [
    { commands := [",n"], prints := ["1\tone", "2\ttwo", "3\tthree"] },
    { commands := ["2l"], prints := ["two$"] },
    { file := ["a\tb\\c"], commands := ["l"], prints := ["a\\tb\\\\c$"] },
    { file := ["a$b"], commands := ["$l"], prints := ["a\\$b$"] },
    { file := ["\x01"], commands := ["l"], prints := ["\\001$"] },
    { file := ["\x07\x08\x0c\r\x0b"], commands := ["l"], prints := ["\\a\\b\\f\\r\\v$"] },
    { file := ["one", "", "three"], commands := [",l"], prints := ["one$", "$", "three$"] },
    { file := ["", ""], commands := [",n"], prints := ["1\t", "2\t"] },
    { file := ["a b"], commands := ["l"], prints := ["a b$"] },
    { file := ["é"], commands := ["l"], prints := ["\\303\\251$"] },
    {
      file := ["xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"]
      commands := ["l"]
      filter := "sed -e ':a' -e '/\\\\$/N; s/\\\\\\n//; ta'"
      prints := ["xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx$"]
    },
    {
      file := ["xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"]
      commands := ["l"]
      filter := "awk 'length > 200'"
    }],
  .compliance [.look] [
    {
      file := ["xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"]
      commands := ["p"]
      prints := ["xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"]
    },
    { commands := ["9-7p"], prints := ["two"] },
    { commands := ["1-3+4p"], prints := ["two"] },
    { commands := ["1++p"], prints := ["three"] },
    { commands := ["$--p"], prints := ["one"] },
    { commands := ["1;2;3p"], prints := ["two", "three"] },
    { commands := ["+0p"], prints := ["three"] },
    { commands := ["007-5p"], prints := ["two"] }],
  .compliance [.display] [
    { file := ["\x7f"], commands := ["l"], prints := ["\\177$"] },
    {
      setup := "printf 'a\\000b\\n' > file"
      commands := ["l"]
      prints := ["a\\000b$"]
      leavesIn := "nothing"
      leavesNothing := true
    },
    {
      setup := "printf '\\377\\n' > file"
      commands := ["l"]
      prints := ["\\377$"]
      leavesIn := "nothing"
      leavesNothing := true
    }]]

public def scrolling : List (Group (List Session)) := [
  .basic [.display] [
    { commands := ["1z"], prints := ["one", "two", "three"] },
    { commands := ["1", "z"], prints := ["one", "two", "three"] },
    { commands := ["1z2"], prints := ["one", "two"] },
    { commands := ["1z2", ".="], prints := ["one", "two", "2"] },
    { commands := ["1z2", "z"], prints := ["one", "two", "three"] },
    { commands := ["2z9"], prints := ["two", "three"] },
    { commands := ["1z2n"], prints := ["1\tone", "2\ttwo"] },
    { commands := ["z"], prints := ["?"], succeeds := false }]]

public def helping : List (Group (List Session)) := [
  .basic [.help] [
    { commands := ["H"] },
    { commands := ["h"] },
    { commands := ["H", "H", "D"], prints := ["?"], succeeds := false }],
  .basic [.display, .help] [
    { commands := ["Hp"], prints := ["three"] },
    { commands := ["hn"], prints := ["3\tthree"] }]]

public def prompting : List (Group (List Session)) := [
  .basic [.look] [
    {
      options := ["-s", "-p", "> "]
      commands := ["D", "Q"]
      prints := ["> ?", "> "]
      endsAtPrompt := true
      succeeds := false
    }],
  .basic [.change] [
    {
      options := ["-s", "-p", "> "]
      commands := ["a", "x", ".", "p", "Q"]
      prints := ["> > x", "> "]
      endsAtPrompt := true
    }],
  .basic [.help] [
    { commands := ["P"], prints := ["*"], endsAtPrompt := true },
    { commands := ["P", "P"], prints := ["*"], endsAtPrompt := true },
    { commands := ["P", "p", "q"], prints := ["*three", "*"], endsAtPrompt := true },
    { options := ["-s", "-p", "> "], commands := ["P", "p"], prints := ["> three"] },
    { commands := ["P", "a", "x", ".", "p", "Q"], prints := ["**x", "*"], endsAtPrompt := true },
    {
      options := ["-s", "-p", "> "]
      commands := ["P", "P", "p", "Q"]
      prints := ["> > three", "> "]
      endsAtPrompt := true
    }],
  .compliance [.look] [
    { options := ["-s", "-p", "é "], commands := ["q"], prints := ["é "], endsAtPrompt := true }],
  .compliance [.display, .help] [
    { commands := ["Pp", "Q"], prints := ["three", "*"], endsAtPrompt := true }]]

public def lineNumbers : List (Group (List Session)) := [
  .basic [.look] [
    { commands := ["="], prints := ["3"] },
    { commands := ["1", "="], prints := ["one", "3"] },
    { commands := ["1", ".="], prints := ["one", "1"] },
    { commands := ["1,2p", ".="], prints := ["one", "two", "2"] },
    { file := [], commands := ["="], prints := ["0"] },
    { commands := ["1,$="], prints := ["3"] }],
  .basic [.display] [
    { commands := ["=p"], prints := ["3", "three"] }],
  .basic [.regex] [
    { commands := ["/two/="], prints := ["2"] }],
  .compliance [.look] [
    {
      setup := "seq 100000 > file"
      commands := ["$="]
      prints := ["100000"]
      leavesIn := "nothing"
      leavesNothing := true
    }]]

public def errors : List (Group (List Session)) := [
  .basic [.look] [
    { commands := ["D"], prints := ["?"], succeeds := false },
    { commands := ["4p"], prints := ["?"], succeeds := false },
    { commands := ["0p"], prints := ["?"], succeeds := false },
    { commands := ["2,1p"], prints := ["?"], succeeds := false },
    { commands := ["1q"], prints := ["?"], succeeds := false },
    { file := [], commands := ["p"], prints := ["?"], succeeds := false },
    { file := [], commands := [""], prints := ["?"], succeeds := false },
    { commands := ["3", ""], prints := ["three", "?"], succeeds := false },
    {
      onTerminal := true
      commands := ["1", "9p", ".="]
      prints := ["one", "?", "1"]
      checksExit := false
    },
    { commands := ["1-2p"], prints := ["?"], succeeds := false },
    { commands := ["-9p"], prints := ["?"], succeeds := false },
    { commands := ["+p"], prints := ["?"], succeeds := false },
    { commands := ["$+1p"], prints := ["?"], succeeds := false },
    { commands := ["1,9p"], prints := ["?"], succeeds := false },
    { commands := ["1Q"], prints := ["?"], succeeds := false },
    { commands := ["9p"], prints := ["?"], succeeds := false },
    { onTerminal := true, commands := ["9p", "1p"], prints := ["?", "one"], checksExit := false }],
  .basic [.change] [
    { file := [], commands := ["c"], prints := ["?"], succeeds := false },
    { file := [], commands := ["1i"], prints := ["?"], succeeds := false }],
  .basic [.save] [
    { commands := ["wfile"], prints := ["?"], succeeds := false }],
  .basic [.display] [
    { commands := ["1z0"], prints := ["?"], succeeds := false },
    { file := [], commands := ["z"], prints := ["?"], succeeds := false }],
  .basic [.help] [
    { commands := ["1h"], prints := ["?"], succeeds := false },
    { commands := ["1P"], prints := ["?"], succeeds := false },
    { commands := ["1H"], prints := ["?"], succeeds := false }],
  .basic [.move] [
    { commands := ["1,3m2"], prints := ["?"], succeeds := false },
    { commands := ["3m9"], prints := ["?"], succeeds := false },
    { file := [], commands := ["j"], prints := ["?"], succeeds := false },
    { file := [], commands := ["m0"], prints := ["?"], succeeds := false },
    { file := [], commands := ["t0"], prints := ["?"], succeeds := false },
    { commands := ["m"], prints := ["?"], succeeds := false }],
  .basic [.marks] [
    { commands := ["'ap"], prints := ["?"], succeeds := false },
    { commands := ["kA"], prints := ["?"], succeeds := false },
    { commands := ["k"], prints := ["?"], succeeds := false },
    { file := [], commands := ["kx"], prints := ["?"], succeeds := false }],
  .basic [.undo] [
    { commands := ["1u"], prints := ["?"], succeeds := false }],
  .basic [.files] [
    { commands := ["1e"], prints := ["?"], succeeds := false },
    { commands := ["1f"], prints := ["?"], succeeds := false }],
  .basic [.shell] [
    { commands := ["1!true"], prints := ["?"], succeeds := false }],
  .basic [.substitute] [
    { file := [], commands := ["s/a/b/"], prints := ["?"], succeeds := false }],
  .compliance [.look] [
    { commands := ["1;9p"], prints := ["?"], succeeds := false },
    { commands := ["9;1p"], prints := ["?"], succeeds := false },
    { commands := ["qq"], prints := ["?"], succeeds := false },
    { commands := ["pz"], prints := ["?"], succeeds := false },
    { commands := ["p1"], prints := ["?"], succeeds := false },
    { commands := ["=x"], prints := ["?"], succeeds := false },
    { commands := ["1,2,3q"], prints := ["?"], succeeds := false },
    { commands := ["é"], prints := ["?"], succeeds := false },
    { commands := ["1 2 3 4p"], prints := ["?"], succeeds := false }],
  .compliance [.change] [
    { commands := ["a1"], prints := ["?"], succeeds := false }],
  .compliance [.move] [
    { commands := ["mx"], prints := ["?"], succeeds := false },
    { commands := ["1mz"], prints := ["?"], succeeds := false }],
  .compliance [.marks] [
    { commands := ["1,'zp"], prints := ["?"], succeeds := false },
    { commands := ["'"], prints := ["?"], succeeds := false },
    { commands := ["'1p"], prints := ["?"], succeeds := false }]]

public def explanations : List (Group (List Session)) := [
  .basic [.help] [
    {
      onTerminal := true
      commands := ["D", "h"]
      prints := ["?", "Unknown command"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := ["D", "h", "h"]
      prints := ["?", "Unknown command", "Unknown command"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := ["D", "1p", "h"]
      prints := ["?", "one", "Unknown command"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := ["4p", "D", "h"]
      prints := ["?", "?", "Unknown command"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := ["D", "H"]
      prints := ["?", "Unknown command"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := ["D", "H", "4p"]
      prints := ["?", "Unknown command", "?", "Invalid address"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := ["D", "H", "H", "4p"]
      prints := ["?", "Unknown command", "?"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := ["H", "D", "4p"]
      prints := ["?", "Unknown command", "?", "Invalid address"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := ["H", "D", "h"]
      prints := ["?", "Unknown command", "Unknown command"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := ["1d", "q", "h", "q"]
      prints := ["?", "Warning: buffer modified"]
      checksExit := false
    }],
  .basic [.display, .help] [
    {
      onTerminal := true
      commands := ["D", "hp"]
      prints := ["?", "Unknown command", "three"]
      checksExit := false
    }]]

public def errorMessages : List (Group (List Session)) := [
  .basic [.help] [
    { commands := ["H", "D"], prints := ["?", "Unknown command"], succeeds := false },
    { commands := ["H", "4p"], prints := ["?", "Invalid address"], succeeds := false },
    { commands := ["H", "0p"], prints := ["?", "Invalid address"], succeeds := false },
    { commands := ["H", "2,1p"], prints := ["?", "Invalid address"], succeeds := false },
    { commands := ["H", "1q"], prints := ["?", "Unexpected address"], succeeds := false },
    { commands := ["H", "1h"], prints := ["?", "Unexpected address"], succeeds := false },
    { commands := ["H", "pq"], prints := ["?", "Invalid command suffix"], succeeds := false },
    {
      commands := ["H", "wfile"]
      prints := ["?", "Unexpected command suffix"]
      succeeds := false
    },
    {
      commands := ["H", "w nodir/x"]
      prints := ["?", "Cannot open output file"]
      diagnoses := true
      succeeds := false
    },
    { file := [], commands := ["H", "p"], prints := ["?", "Invalid address"], succeeds := false },
    {
      operands := []
      commands := ["H", "w"]
      prints := ["?", "No current filename"]
      succeeds := false
    },
    {
      commands := ["H", "1d", "q", "q"]
      prints := ["?", "Warning: buffer modified"]
      succeeds := false
    }],
  .basic [.display, .help] [
    { commands := ["H", "1z0"], prints := ["?", "Invalid command suffix"], succeeds := false }],
  .basic [.help, .move] [
    { commands := ["H", "1m9"], prints := ["?", "Invalid address"], succeeds := false },
    { commands := ["H", "1,3m2"], prints := ["?", "Invalid destination"], succeeds := false }],
  .basic [.help, .marks] [
    { commands := ["H", "'ap"], prints := ["?", "Invalid address"], succeeds := false },
    { commands := ["H", "'Ap"], prints := ["?", "Invalid mark character"], succeeds := false },
    { commands := ["H", "kA"], prints := ["?", "Invalid mark character"], succeeds := false },
    { commands := ["H", "k"], prints := ["?", "Invalid command suffix"], succeeds := false }],
  .basic [.help, .undo] [
    { commands := ["H", "u"], prints := ["?", "Nothing to undo"], succeeds := false }],
  .basic [.help, .files] [
    { commands := ["H", "1e file"], prints := ["?", "Unexpected address"], succeeds := false },
    {
      commands := ["H", "e nofile"]
      prints := ["?", "Cannot open input file"]
      diagnoses := true
      succeeds := false
    },
    {
      commands := ["H", "r nofile"]
      prints := ["?", "Cannot open input file"]
      diagnoses := true
      succeeds := false
    },
    {
      operands := []
      commands := ["H", "f"]
      prints := ["?", "No current filename"]
      succeeds := false
    },
    {
      commands := ["H", "1d", "e file", "q"]
      prints := ["?", "Warning: buffer modified"]
      succeeds := false
    }],
  .basic [.help, .shell] [
    { commands := ["H", "!!"], prints := ["?", "No previous command"], succeeds := false }],
  .basic [.help, .substitute] [
    {
      commands := ["H", "1s/o/0/x"]
      prints := ["?", "Invalid command suffix"]
      succeeds := false
    }]]

public def deleting : List (Group (List Session)) := [
  .basic [.change] [
    { commands := ["2d", ",p", "Q"], prints := ["one", "three"] },
    { commands := ["1,2d", ",p", "Q"], prints := ["three"] },
    { commands := ["1d", ".=", "Q"], prints := ["1"] },
    { commands := ["$d", ".=", "Q"], prints := ["2"] },
    { commands := [",d", "=", "Q"], prints := ["0"] }],
  .basic [.save] [
    { commands := [",d", "w"], leaves := [] }],
  .basic [.display] [
    { commands := ["1dp", "Q"], prints := ["two"] },
    { commands := ["2dn", "Q"], prints := ["2\tthree"] },
    { commands := ["2dp", "Q"], prints := ["three"] },
    { commands := ["1,2dl", "Q"], prints := ["three$"] }],
  .basic [.marks] [
    { commands := ["2ka", "'ad", ",p", "Q"], prints := ["one", "three"] }],
  .compliance [.change] [
    { commands := ["1,2,3d", ",p", "Q"], prints := ["one"] }]]

public def inserting : List (Group (List Session)) := [
  .basic [.change] [
    { commands := ["a", "four", ".", ",p", "Q"], prints := ["one", "two", "three", "four"] },
    { commands := ["0a", "zero", ".", ",p", "Q"], prints := ["zero", "one", "two", "three"] },
    { commands := ["2i", "x", "y", ".", ",p", "Q"], prints := ["one", "x", "y", "two", "three"] },
    { commands := ["2c", "x", ".", ",p", "Q"], prints := ["one", "x", "three"] },
    { commands := ["1,2c", "x", "y", "z", ".", ",p", "Q"], prints := ["x", "y", "z", "three"] },
    { commands := ["1a", "x", "y", ".", ".=", "Q"], prints := ["3"] },
    { commands := ["1a", ".", ".="], prints := ["1"] },
    { file := [], commands := ["a", "x", ".", ",p", "Q"], prints := ["x"] },
    { commands := ["2i", ".", ",p"], prints := ["one", "two", "three"] },
    { commands := ["2c", ".", ",p", "Q"], prints := ["one", "three"] },
    { commands := ["0i", "zero", ".", ",p", "Q"], prints := ["zero", "one", "two", "three"] },
    { file := [], commands := ["i", "x", ".", ",p", "Q"], prints := ["x"] },
    { commands := ["a", "..", " .", "", ".", "4,$p", "Q"], prints := ["..", " .", ""] },
    { commands := ["a", "x", ".", ",p", "Q"], prints := ["one", "two", "three", "x"] },
    {
      commands := ["a", "p", "q", "Q", ".", ",p", "Q"]
      prints := ["one", "two", "three", "p", "q", "Q"]
    },
    { commands := ["1c", "x", ".", "2c", "y", ".", ",p", "Q"], prints := ["x", "y", "three"] },
    { commands := [",c", "x", ".", ",p", "Q"], prints := ["x"] },
    { commands := ["a", ".", "p"], prints := ["three"] }],
  .basic [.display] [
    { commands := ["1ap", "x", ".", "Q"], prints := ["x"] },
    { commands := ["2an", "x", ".", "Q"], prints := ["3\tx"] },
    { commands := ["2ip", "x", ".", "Q"], prints := ["x"] },
    { commands := ["1,2cl", "x", ".", "Q"], prints := ["x$"] }],
  .compliance [.change] [
    { commands := ["a", ". ", ".. ", ".", "4,$p", "Q"], prints := [". ", ".. "] },
    { commands := ["a", "\\", ".", "$p", "Q"], prints := ["\\"] },
    { commands := ["a", "é", ".", "$p", "Q"], prints := ["é"] }]]

public def rearranging : List (Group (List Session)) := [
  .basic [.move] [
    { commands := ["1,2j", ",p", "Q"], prints := ["onetwo", "three"] },
    { commands := ["1,2j", ".=", "Q"], prints := ["1"] },
    { commands := ["1m$", ",p", "Q"], prints := ["two", "three", "one"] },
    { commands := ["3m0", ",p", "Q"], prints := ["three", "one", "two"] },
    { commands := ["1,2m3", ".=", "Q"], prints := ["3"] },
    { commands := ["1t.", ",p", "Q"], prints := ["one", "two", "three", "one"] },
    { commands := ["2,3t0", ",p", "Q"], prints := ["two", "three", "one", "two", "three"] },
    { commands := ["1t1", ".=", "Q"], prints := ["2"] },
    { commands := ["2j", ",p"], prints := ["one", "two", "three"] },
    { commands := ["1,3j", ",p", "Q"], prints := ["onetwothree"] },
    { commands := ["1,2m0", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["1m.", ",p", "Q"], prints := ["two", "three", "one"] },
    { commands := ["1,2m$", ",p", "Q"], prints := ["three", "one", "two"] },
    { commands := ["1", "m+1", ",p", "Q"], prints := ["one", "two", "one", "three"] },
    { commands := [",t0", ",p", "Q"], prints := ["one", "two", "three", "one", "two", "three"] },
    { commands := ["j"], prints := ["?"], succeeds := false },
    { commands := [",j", ",p", "Q"], prints := ["onetwothree"] }],
  .basic [.display, .move] [
    { commands := ["1,2jp", "Q"], prints := ["onetwo"] },
    { commands := ["1t0p", "Q"], prints := ["one"] },
    { commands := ["1m2n", "Q"], prints := ["2\tone"] },
    { commands := ["1t2l", "Q"], prints := ["one$"] },
    { commands := ["2,3jl", "Q"], prints := ["twothree$"] }],
  .basic [.move, .marks] [
    { commands := ["3ka", "1m'a", ",p", "Q"], prints := ["two", "three", "one"] }],
  .basic [.move, .substitute] [
    { commands := ["1,2j", "s/n/&/p", "Q"], prints := ["onetwo"] }],
  .compliance [.move] [
    { commands := ["1t$-1", ",p", "Q"], prints := ["one", "two", "one", "three"] },
    { commands := ["1,3m1+2", ",p", "Q"], prints := ["one", "two", "three"] }]]

public def currentLines : List (Group (List Session)) := [
  .basic [.look] [
    { commands := ["1", "$=", ".="], prints := ["one", "3", "1"] }],
  .basic [.change] [
    { commands := ["1", "2a", ".", ".="], prints := ["one", "2"] },
    { commands := ["1,2c", "x", "y", ".", ".=", "Q"], prints := ["2"] },
    { commands := ["2c", ".", ".=", "Q"], prints := ["2"] },
    { commands := ["$c", ".", ".=", "Q"], prints := ["2"] },
    { commands := ["2i", "x", "y", ".", ".=", "Q"], prints := ["3"] },
    { commands := ["2i", ".", ".="], prints := ["2"] }],
  .basic [.save] [
    { commands := ["1", "w", ".="], prints := ["one", "1"] }],
  .basic [.display] [
    { commands := ["1,2l", ".="], prints := ["one$", "two$", "2"] },
    { commands := ["1,2n", ".="], prints := ["1\tone", "2\ttwo", "2"] }],
  .basic [.help] [
    { commands := ["1", "H", ".="], prints := ["one", "1"] }],
  .basic [.move] [
    { commands := ["1", "2j", ".="], prints := ["one", "1"] }],
  .basic [.marks] [
    { commands := ["1", "2ka", ".="], prints := ["one", "1"] }],
  .basic [.files] [
    { commands := ["1r file", ".=", "Q"], prints := ["4"] },
    { commands := ["1", "f", ".="], prints := ["one", "file", "1"] },
    { commands := ["1", "e file", ".="], prints := ["one", "3"] }],
  .basic [.shell] [
    { commands := ["1", "!true", ".="], prints := ["one", "1"] }]]

public def afterwards : List (Group (List Session)) := [
  .basic [.look] [
    {
      onTerminal := true
      commands := ["1", "D", ".="]
      prints := ["one", "?", "1"]
      checksExit := false
    },
    { commands := ["1", "", ".="], prints := ["one", "two", "2"] }],
  .basic [.change] [
    { commands := ["1a", ".", ".="], prints := ["1"] },
    { commands := [",d", ".=", "Q"], prints := ["0"] },
    { commands := [",c", ".", ".=", "Q"], prints := ["0"] }],
  .basic [.save] [
    { commands := ["1", "1,2w other", ".="], prints := ["one", "1"] }],
  .basic [.display] [
    { commands := ["1z2", ".="], prints := ["one", "two", "2"] }],
  .basic [.help] [
    { commands := ["1", "h", ".="], prints := ["one", "1"] }],
  .basic [.move] [
    { commands := ["2,3j", ".=", "Q"], prints := ["2"] },
    { commands := ["1t0", ".=", "Q"], prints := ["1"] },
    { commands := ["2m0", ".=", "Q"], prints := ["1"] }],
  .basic [.files] [
    { commands := ["1", "E file", ".="], prints := ["one", "3"] },
    { commands := ["0r file", ".=", "Q"], prints := ["3"] }],
  .basic [.substitute] [
    {
      onTerminal := true
      commands := ["3s/t/x/", "1", "2s/zzz/x/", ".=", "Q"]
      prints := ["one", "?", "1"]
      checksExit := false
    }],
  .basic [.global] [
    { commands := ["g/o/+1p", ".="], prints := ["two", "three", "3"] }],
  .basic [.interactive] [
    { commands := ["G/o/", ".=", ".=", ".="], prints := ["one", "1", "two", "2", "2"] }],
  .compliance [.shell] [
    { commands := ["1", "r !true", ".="], prints := ["one", "3"] },
    { commands := ["1", "e !echo x", ".="], prints := ["one", "1"] }]]

public def marking : List (Group (List Session)) := [
  .basic [.marks] [
    { commands := ["2ka", "'ap"], prints := ["two"] },
    { commands := ["1ka", "3kb", "'a,'bp"], prints := ["one", "two", "three"] },
    { commands := ["3ka", "1d", "'a=", "Q"], prints := ["2"] },
    { commands := ["2ka", "2d", "'ap", "Q"], prints := ["?"], succeeds := false },
    { commands := ["1ka", "2ka", "'ap"], prints := ["two"] },
    { commands := ["2ka", "'a-1p", "'a+1p"], prints := ["one", "three"] },
    { commands := ["2ka", "0a", "x", ".", "'a=", "Q"], prints := ["3"] },
    { commands := ["1ka", "3kb", "'a;'bp"], prints := ["one", "two", "three"] },
    { commands := ["1ka", "3kb", "'b,'ap"], prints := ["?"], succeeds := false },
    { commands := ["2ka", "2c", "x", ".", "'ap", "Q"], prints := ["?"], succeeds := false }],
  .basic [.move, .marks] [
    { commands := ["1ka", "1m$", "'a=", "Q"], prints := ["3"] },
    { commands := ["2ka", "1t0", "'a=", "Q"], prints := ["3"] },
    { commands := ["1ka", "1t$", "'a=", "Q"], prints := ["1"] }],
  .basic [.display, .marks] [
    { commands := ["1kap"], prints := ["three"] },
    { commands := ["2kan"], prints := ["3\tthree"] }],
  .basic [.marks, .files] [
    { commands := ["1ka", "E file", "'ap"], prints := ["?"], succeeds := false }],
  .compliance [.marks] [
    {
      commands := ["1ka", "1kb", "1kc", "1kd", "1ke", "1kf", "1kg", "1kh", "1ki", "1kj", "1kk", "1kl", "1km", "1kn", "1ko", "1kp", "1kq", "1kr", "1ks", "1kt", "1ku", "1kv", "1kw", "1kx", "1ky", "1kz", "'ap", "'mp", "'zp"]
      prints := ["one", "one", "one"]
    }]]

public def undoing : List (Group (List Session)) := [
  .basic [.undo] [
    { commands := ["2d", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["a", "x", ".", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["1", "2d", "u", ".=", "Q"], prints := ["one", "1"] },
    { commands := ["2c", "x", ".", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["1i", "x", ".", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["2d", "u", "u", ",p", "Q"], prints := ["one", "three"] },
    { commands := ["1d", "2d", "u", ",p", "Q"], prints := ["two", "three"] },
    { commands := ["u"], prints := ["?"], succeeds := false },
    { commands := ["3c", "x", "y", ".", "u", ".=", "Q"], prints := ["3"] },
    { commands := [",d", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["2d", "u", "u", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["a", "x", ".", "u", "w"] }],
  .basic [.move, .undo] [
    { commands := ["1,2j", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["1m$", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["1t$", "u", ",p", "Q"], prints := ["one", "two", "three"] }],
  .basic [.marks, .undo] [
    {
      commands := ["2d", "p", "1ka", "=", "u", ",p", "Q"]
      prints := ["three", "2", "one", "two", "three"]
    }],
  .basic [.display, .move, .undo] [
    { commands := ["1m$", "un", "Q"], prints := ["3\tthree"] }],
  .basic [.undo, .files] [
    { commands := ["r file", "u", ",p", "Q"], prints := ["one", "two", "three"] }],
  .basic [.undo, .substitute] [
    { commands := ["1s/o/0/", "u", ",p", "Q"], prints := ["one", "two", "three"] }],
  .basic [.undo, .global] [
    { commands := ["g/o/d", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["g/o/s/o/0/", "u", ",p", "Q"], prints := ["one", "two", "three"] },
    { commands := ["v/o/d", "u", ",p", "Q"], prints := ["one", "two", "three"] }],
  .basic [.undo, .interactive] [
    {
      commands := ["G/o/", "d", "d", "u", ",p", "Q"]
      prints := ["one", "two", "one", "two", "three"]
    },
    { commands := ["V/o/", "d", "u", ",p", "Q"], prints := ["three", "one", "two", "three"] }]]

public def unsavedChanges : List (Group (List Session)) := [
  .basic [.save] [
    { commands := ["1d", "q", "q"], prints := ["?"], succeeds := false },
    { commands := ["1d"], prints := ["?"], succeeds := false },
    {
      onTerminal := true
      commands := ["1d", "q", "1d", "q", "q"]
      prints := ["?", "?"]
      checksExit := false
    },
    { commands := ["1d", "w", "q"], leaves := ["two", "three"] },
    { commands := ["1d", "w other", "q"] },
    { commands := ["1d", "1w other", "q", "q"], prints := ["?"], succeeds := false },
    { commands := ["a", ".", "q"] },
    {
      onTerminal := true
      commands := ["1d", "q", "p", "q"]
      prints := ["?", "two"]
      checksExit := false
    },
    { commands := ["i", ".", "q"] }],
  .basic [.move] [
    { commands := ["1m0", "1m$", "q", "q"], prints := ["?"], succeeds := false },
    { commands := ["1t.", "q", "q"], prints := ["?"], succeeds := false },
    { commands := ["1,2j", "q", "q"], prints := ["?"], succeeds := false }],
  .basic [.marks] [
    { commands := ["1ka", "q"] }],
  .basic [.files] [
    {
      onTerminal := true
      commands := ["1d", "e file", "e file"]
      prints := ["?"]
      checksExit := false
    },
    { commands := ["r file", "q", "q"], prints := ["?"], succeeds := false },
    { commands := ["1d", "E file", "1d", "q", "q"], prints := ["?"], succeeds := false },
    { commands := ["1d", "E file", "q"] },
    {
      onTerminal := true
      commands := ["1d", "e", "q"]
      prints := ["?"]
      checksExit := false
    }],
  .basic [.shell] [
    { commands := ["1d", "w !true", "q", "q"], prints := ["?"], succeeds := false }],
  .basic [.substitute] [
    { commands := ["1s/o/o/", "Q"] },
    { commands := ["1s/o/o/", "q", "q"], prints := ["?"], succeeds := false }],
  .basic [.global] [
    { commands := ["g/o/d", "q", "q"], prints := ["?"], succeeds := false }],
  .compliance [.save] [
    { commands := ["1d", "1,$w other", "q"] },
    { commands := ["1d", .unterminated "q"], prints := ["?"], succeeds := false }]]

public def unfinishedInput : List (Group (List Session)) := [
  .basic [.save] [
    { commands := ["a", "x"], prints := ["?"], succeeds := false },
    { commands := ["1c", "x"], prints := ["?"], succeeds := false },
    { commands := ["2i", "x", "y"], prints := ["?"], succeeds := false }]]

public def files : List (Group (List Session)) := [
  .basic [.look] [
    {
      setup := "printf 'one\\ntwo\\nthree' > file"
      commands := [",p"]
      filter := "cat"
      prints := ["one", "two", "three"]
      leavesIn := "nothing"
      leavesNothing := true
    },
    { file := ["é"], options := [], commands := ["q"], prints := ["3"] }],
  .basic [.change] [
    { commands := ["1d", "Q"] }],
  .basic [.save] [
    { commands := ["w"] },
    { commands := ["2d", "w"], leaves := ["one", "three"] },
    { commands := ["a", "four", ".", "w", "q"], leaves := ["one", "two", "three", "four"] },
    { options := [], commands := ["w"], prints := ["14", "14"] },
    { file := [], commands := ["w"], leaves := [] },
    { operands := [], commands := ["w"], prints := ["?"], succeeds := false },
    {
      setup := "printf 'one\\ntwo\\nthree' > file"
      options := ["-s"]
      commands := ["w"]
      leaves := ["one", "two", "three"]
    },
    { commands := ["w other"], leavesIn := "other" }],
  .basic [.files] [
    { commands := ["f"], prints := ["file"] },
    { commands := ["f other", "f"], prints := ["other", "other"] },
    {
      commands := ["w other", "r other", ",p", "Q"]
      prints := ["one", "two", "three", "one", "two", "three"]
    },
    { commands := ["0r file", ".=", "Q"], prints := ["3"] },
    { commands := ["1d", "E file", ",p"], prints := ["one", "two", "three"] },
    { commands := ["w other", "e other", "f"], prints := ["other"] },
    { commands := ["1d", ".w other", "r other", ",p", "Q"], prints := ["two", "three", "two"] },
    { commands := ["w other", "f"], prints := ["file"] },
    { commands := ["r nofile"], prints := ["?"], diagnoses := true, succeeds := false },
    { commands := ["e nofile"], prints := ["?"], diagnoses := true, succeeds := false },
    {
      setup := "exec 2> /dev/null"
      onTerminal := true
      commands := ["2", "r nofile", ".=", ",p"]
      prints := ["two", "?", "2", "one", "two", "three"]
      checksExit := false
    },
    {
      setup := "exec 2> /dev/null"
      onTerminal := true
      commands := ["e nofile", "="]
      prints := ["?", "0"]
      checksExit := false
    },
    { commands := ["1r /dev/null", ".="], prints := ["1"] },
    { options := [], commands := ["1w other", "r other", "Q"], prints := ["14", "4", "4"] },
    { options := [], commands := ["e file"], prints := ["14", "14"] },
    { commands := ["e file", "1p"], prints := ["one"] },
    { operands := [], commands := ["f"], prints := ["?"], succeeds := false },
    { operands := [], commands := ["e"], prints := ["?"], succeeds := false },
    {
      operands := []
      commands := ["r file", "f", ",p", "Q"]
      prints := ["file", "one", "two", "three"]
    },
    {
      operands := []
      commands := ["a", "x", ".", "w file", "f"]
      prints := ["file"]
      leaves := ["x"]
    },
    { commands := ["f a b", "f"], prints := ["a b", "a b"] },
    { commands := ["w a b", "e a b", ",p"], prints := ["one", "two", "three"] },
    { commands := ["1,2w other", "r other", "=", "Q"], prints := ["5"] },
    { commands := ["1w other", "2w other", "e other", ",p"], prints := ["two"] },
    { commands := ["1w other", "f"], prints := ["file"], leaves := ["one"], leavesIn := "other" },
    { commands := ["1d", "E", ",p"], prints := ["one", "two", "three"] },
    {
      commands := ["1d", "w", "e", ",p"]
      prints := ["two", "three"]
      leaves := ["two", "three"]
    },
    {
      setup := "exec 2> /dev/null"
      onTerminal := true
      commands := ["E other", "f"]
      prints := ["?", "other"]
      checksExit := false
    },
    {
      commands := ["1w new", "e new", ",p"]
      prints := ["one"]
      leaves := ["one"]
      leavesIn := "new"
    }],
  .basic [.shell] [
    { commands := ["w !cat"], prints := ["one", "two", "three"] },
    { commands := ["e !echo hi", "p"], prints := ["hi"] },
    { commands := ["e !echo x", "f"], prints := ["file"] },
    { commands := ["r !echo x", "f", "Q"], prints := ["file"] },
    { commands := ["w !true", "f"], prints := ["file"] },
    { operands := [], commands := ["e !echo x", "f"], prints := ["?"], succeeds := false },
    { operands := [], commands := ["r !echo x", "f", "Q"], prints := ["?"], succeeds := false },
    { commands := ["0r !cat %", "=", "Q"], prints := ["cat file", "6"] },
    { commands := ["1w !cat - %"], prints := ["cat - file", "one", "one", "two", "three"] },
    { commands := ["e !cat %", "="], prints := ["cat file", "3"] },
    { options := [], commands := ["r !echo x", "Q"], prints := ["14", "2"] },
    { options := [], commands := ["e !echo x"], prints := ["14", "2"] },
    { options := [], commands := ["1w !cat"], prints := ["14", "one", "4"] }],
  .compliance [.look] [
    {
      setup := "rm file; printf '%099d\\n' 0 > file"
      options := []
      commands := ["q"]
      prints := ["100"]
      leavesIn := "nothing"
      leavesNothing := true
    },
    {
      setup := "printf '%0100000d\\n' 0 > file"
      commands := ["$p"]
      filter := "wc -c | tr -d ' '"
      prints := ["100001"]
      leavesIn := "nothing"
      leavesNothing := true
    }],
  .compliance [.save] [
    {
      setup := "chmod 444 file"
      commands := ["1w"]
      prints := ["?"]
      diagnoses := true
      succeeds := false
    },
    {
      setup := "ln -s file link"
      operands := ["link"]
      commands := ["w"]
      leaves := ["one", "two", "three"]
    },
    {
      setup := "ln file link"
      commands := ["1d", "w"]
      leaves := ["two", "three"]
      leavesIn := "link"
    },
    {
      setup := "seq 100000 > file; cp file copy"
      commands := ["w"]
      filter := "cmp file copy"
      leavesIn := "nothing"
      leavesNothing := true
    }],
  .compliance [.files] [
    { commands := ["e  file", "p"], prints := ["three"] },
    {
      setup := "mkdir dir"
      commands := ["r dir"]
      prints := ["?"]
      diagnoses := true
      succeeds := false
    },
    {
      setup := "mkdir dir"
      commands := ["w dir"]
      prints := ["?"]
      diagnoses := true
      succeeds := false
    },
    {
      setup := "chmod 000 file"
      operands := []
      commands := ["r file"]
      prints := ["?"]
      leavesIn := "nothing"
      leavesNothing := true
      diagnoses := true
      succeeds := false
    },
    {
      setup := "mkdir x"
      commands := ["e other"]
      prints := ["?"]
      diagnoses := true
      succeeds := false
    },
    { commands := ["r /dev/null", "="], prints := ["3"] },
    { commands := ["w /dev/null", "f"], prints := ["file"] },
    { setup := ": > other", commands := ["e other", "=", "f"], prints := ["0", "other"] }]]

public def writeErrors : List (Group (List Session)) := [
  .basic [.robustness] [
    {
      setup := "trap '' XFSZ; ulimit -f 0"
      commands := ["w"]
      prints := ["?"]
      leaves := []
      diagnoses := true
      succeeds := false
    },
    {
      setup := "trap '' XFSZ; ulimit -f 0"
      commands := ["w other"]
      prints := ["?"]
      leaves := []
      leavesIn := "other"
      diagnoses := true
      succeeds := false
    }]]

public def shell : List (Group (List Session)) := [
  .basic [.shell] [
    { commands := ["!echo hi"], prints := ["hi"] },
    { options := [], commands := ["!echo hi"], prints := ["14", "hi", "!"] },
    { commands := ["r !echo hi", "p", "Q"], prints := ["hi"] },
    { commands := ["1,2w !cat"], prints := ["one", "two"] },
    { commands := ["!echo hi", "!!"], prints := ["hi", "echo hi", "hi"] },
    { commands := ["!echo %"], prints := ["echo file", "file"] },
    { commands := ["!!"], prints := ["?"], succeeds := false },
    { commands := ["!false", "p"], prints := ["three"] },
    { commands := ["!echo a; echo b"], prints := ["a", "b"] },
    { commands := ["!echo hi", "!! there"], prints := ["hi", "echo hi there", "hi there"] },
    { commands := ["!echo %", "!!"], prints := ["echo file", "file", "echo file", "file"] },
    { commands := ["!cat file"], prints := ["one", "two", "three"] },
    { operands := [], commands := ["!echo %"], prints := ["?"], succeeds := false },
    { commands := ["1", "!true", "p"], prints := ["one", "one"] },
    {
      options := []
      commands := ["!echo hi", "q"]
      filter := "tail -n +2"
      prints := ["hi", "!"]
    }],
  .compliance [.shell] [
    { commands := ["!echo \\%"], prints := ["%"] },
    { commands := ["!"] },
    { commands := ["!echo x >&2"], diagnoses := true },
    { setup := "export SHELL=/usr/bin/false", commands := ["!echo hi"], prints := ["hi"] },
    {
      setup := "export SHELL=/usr/bin/false"
      commands := ["r !echo x", "$p", "Q"]
      prints := ["x"]
    }]]

public def options : List (Group (List Session)) := [
  .basic [.look] [
    { options := ["-x"], commands := ["q"], diagnoses := true, succeeds := false },
    {
      options := ["-p"]
      operands := []
      commands := ["q"]
      diagnoses := true
      succeeds := false
    }],
  .basic [.robustness] [
    { options := ["-sp", "> "], commands := ["q"], prints := ["> "], endsAtPrompt := true },
    { options := ["-s", "-p> "], commands := ["q"], prints := ["> "], endsAtPrompt := true },
    { options := ["-ss"], commands := ["p"], prints := ["three"] }]]

public def signals : List (Group (List Session)) := [
  .basic [.robustness] [
    { commands := ["1", .signal "INT", "p"], filter := "grep .", prints := ["one", "?", "one"] },
    {
      commands := ["a", "x", .signal "INT", ",p", "Q"]
      filter := "grep ."
      prints := ["?", "one", "two", "three", "x"]
    },
    { commands := ["1d", .signal "HUP", "1p"], leaves := ["two", "three"], leavesIn := "ed.hup" },
    { commands := ["1d", .signal "HUP"] },
    {
      onTerminal := true
      commands := ["1d", "q", .signal "HUP"]
      prints := ["?"]
      leaves := ["two", "three"]
      leavesIn := "ed.hup"
    },
    {
      commands := ["1", .signal "HUP"]
      prints := ["one"]
      leavesIn := "ed.hup"
      leavesNothing := true
    },
    { commands := ["1d", "w other", .signal "HUP"], leavesIn := "ed.hup", leavesNothing := true },
    { commands := [",d", .signal "HUP"], leavesIn := "ed.hup", leavesNothing := true },
    {
      setup := "mkdir ed.hup"
      commands := ["1d", .signal "HUP"]
      leaves := ["two", "three"]
      leavesIn := "../home/ed.hup"
      diagnoses := true
    },
    {
      commands := ["1d", .signal "INT", ",p", "Q"]
      filter := "grep ."
      prints := ["?", "two", "three"]
    }],
  .basic [.help, .robustness] [
    {
      commands := ["H", .signal "INT", "p"]
      filter := "grep ."
      prints := ["?", "Interrupt", "three"]
    }],
  .compliance [.robustness] [
    { commands := ["1", .signal "QUIT", "p"], prints := ["one", "one"] },
    { commands := ["1d", .signal "TERM"], succeeds := false },
    {
      commands := ["1d", "a", "x", .signal "HUP"]
      leaves := ["two", "x", "three"]
      leavesIn := "ed.hup"
    },
    {
      setup := "export HOME=/nonexistent; mkdir ed.hup"
      commands := ["1d", .signal "HUP"]
      leavesIn := "nothing"
      leavesNothing := true
      diagnoses := true
      succeeds := false
    },
    {
      setup := "echo old > ed.hup"
      commands := ["1d", .signal "HUP"]
      leaves := ["two", "three"]
      leavesIn := "ed.hup"
    }]]

public def terminals : List (Group (List Session)) := [
  .basic [.robustness] [
    { onTerminal := true, commands := ["p", "q"], prints := ["three"] },
    {
      onTerminal := true
      commands := ["D", "1p", "q"]
      prints := ["?", "one"]
      checksExit := false
    },
    { onTerminal := true, commands := ["p", .unterminated "\x04"], prints := ["three"] },
    {
      onTerminal := true
      commands := ["1d", .unterminated "\x04", .unterminated "\x04"]
      prints := ["?"]
      checksExit := false
    },
    {
      options := ["-s", "-p", "> "]
      onTerminal := true
      commands := ["p", "q"]
      prints := ["> three", "> "]
      endsAtPrompt := true
    },
    {
      onTerminal := true
      commands := ["a", "x", .unterminated "\x03", "p", "Q"]
      filter := "grep ."
      prints := ["?", "x"]
    }],
  .compliance [.display, .robustness] [
    {
      setup := "stty rows 10; seq 100 > file"
      onTerminal := true
      commands := ["1z", ".=", "q"]
      prints := ["1", "2", "3", "4", "5", "6", "7", "8", "8"]
      leavesIn := "nothing"
      leavesNothing := true
    }],
  .compliance [.shell, .robustness] [
    {
      onTerminal := true
      commands := ["!sleep 9; echo late", .unterminated "\x03", "p", "q"]
      filter := "grep -E 'late|three'"
      prints := ["three"]
    }]]

public def searching : List (Group (List Session)) := [
  .basic [.regex] [
    { commands := ["/two/p"], prints := ["two"] },
    { commands := ["?one?p"], prints := ["one"] },
    { commands := ["1", "/o/p"], prints := ["one", "two"] },
    { commands := ["/one/,/two/p"], prints := ["one", "two"] },
    { commands := ["/two"], prints := ["two"] },
    { commands := ["/one/p"], prints := ["one"] },
    { commands := ["1", "?three?p"], prints := ["one", "three"] },
    { commands := ["1", "?two"], prints := ["one", "two"] },
    { commands := ["/one/+1p"], prints := ["two"] },
    { commands := ["/two/", "//p"], prints := ["two", "two"] },
    { commands := ["?two?", "??p"], prints := ["two", "two"] },
    { commands := ["/one/;/t/p"], prints := ["one", "two"] },
    { file := ["a/b", "c"], commands := ["/a\\/b/p"], prints := ["a/b"] },
    { commands := ["/^t.*e$/p"], prints := ["three"] },
    { commands := ["/zzz/p"], prints := ["?"], succeeds := false },
    { commands := ["//p"], prints := ["?"], succeeds := false },
    { commands := ["1", "/o/"], prints := ["one", "two"] },
    { commands := ["2", "/o/"], prints := ["two", "one"] },
    { commands := ["2", "?o?"], prints := ["two", "one"] },
    { commands := ["1", "?o?"], prints := ["one", "two"] },
    { commands := ["3", "?o?"], prints := ["three", "two"] },
    { commands := ["1", "/t/;//p"], prints := ["one", "two", "three"] },
    { commands := ["/one/,/three/p"], prints := ["one", "two", "three"] },
    { commands := ["?three?-1p"], prints := ["two"] },
    { commands := ["/one/ +1 p"], prints := ["two"] },
    { commands := ["/ONE/p"], prints := ["?"], succeeds := false },
    { file := ["a/b", "c"], commands := ["?a/b?p"], prints := ["a/b"] },
    { commands := ["/two/d", ",p", "Q"], prints := ["one", "three"] },
    { commands := ["/one"], prints := ["one"] },
    { commands := ["?two"], prints := ["two"] },
    { commands := ["/one/;/two"], prints := ["two"] }],
  .basic [.marks, .regex] [
    { commands := ["/one/ka", "'a="], prints := ["1"] }],
  .basic [.substitute] [
    { commands := ["s/three/x/", "/two/", "//p", "Q"], prints := ["two", "two"] }],
  .compliance [.regex] [
    { file := ["a/b", "c"], commands := ["/[/]/p"], prints := ["a/b"] },
    { file := ["a?b", "c"], commands := ["?a\\?b?p"], prints := ["a?b"] },
    { file := ["a?b", "c"], commands := ["/a?b/p"], prints := ["a?b"] },
    { commands := ["1", "2,/three/p"], prints := ["one", "two", "three"] }]]

public def substituting : List (Group (List Session)) := [
  .basic [.substitute] [
    { commands := ["1s/o/0/p", "Q"], prints := ["0ne"] },
    { commands := [",s/e/E/g", ",p", "Q"], prints := ["onE", "two", "thrEE"] },
    { commands := ["2s/w/[&]/p", "Q"], prints := ["t[w]o"] },
    { commands := ["1s/o/0/", ",p", "Q"], prints := ["0ne", "two", "three"] },
    { commands := [",s/o/0/", ".=", "Q"], prints := ["2"] },
    { commands := ["3s/e/E/2p", "Q"], prints := ["threE"] },
    { commands := ["3s/e/E/gp", "Q"], prints := ["thrEE"] },
    { commands := ["1s/\\(o\\)\\(n\\)/\\2\\1/p", "Q"], prints := ["noe"] },
    { commands := ["1s/o/\\&/p", "Q"], prints := ["&ne"] },
    { commands := ["1s/o/0/", "2s/o/%/p", "Q"], prints := ["tw0"] },
    { commands := ["1s/o/%%/p", "Q"], prints := ["%%ne"] },
    { commands := ["1s,o,0,p", "Q"], prints := ["0ne"] },
    { commands := ["1s/o/0", "Q"], prints := ["0ne"] },
    { commands := ["1s/o//p", "Q"], prints := ["ne"] },
    { commands := ["1s/o/0/n", "Q"], prints := ["1\t0ne"] },
    { commands := ["1s/o/0/l", "Q"], prints := ["0ne$"] },
    { commands := ["/two/s//2/p", "Q"], prints := ["2"] },
    { commands := ["1s/n/\\", "/", ",p", "Q"], prints := ["o", "e", "two", "three"] },
    { commands := ["1s/n/\\", "/", ".=", "Q"], prints := ["2"] },
    { commands := ["s/zzz/x/"], prints := ["?"], succeeds := false },
    { commands := ["1s/o/%/"], prints := ["?"], succeeds := false },
    { commands := ["1s/o/0/p", "Q"], prints := ["0ne"] },
    { file := ["abc"], commands := ["s/b*/X/p", "Q"], prints := ["Xabc"] },
    { file := ["aXbabc"], commands := ["s/a.*b/X/p", "Q"], prints := ["Xc"] },
    { file := ["aabbc"], commands := ["s/\\(a*\\)\\(b*\\)/\\2\\1/p", "Q"], prints := ["bbaac"] },
    { file := ["ab"], commands := ["s/a/&&/p", "Q"], prints := ["aab"] },
    { file := ["ab"], commands := ["s/a/\\//p", "Q"], prints := ["/b"] },
    { file := ["ab"], commands := ["s/a/\\\\/p", "Q"], prints := ["\\b"] },
    { file := ["aaaa"], commands := ["s/a/x/3p", "Q"], prints := ["aaxa"] },
    { file := ["a/b"], commands := ["s/\\//x/p", "Q"], prints := ["axb"] },
    { commands := [",s/$/!/", ",p", "Q"], prints := ["one!", "two!", "three!"] },
    { commands := [",s/^/> /", ",p", "Q"], prints := ["> one", "> two", "> three"] },
    {
      file := ["ab", "b", "ac"]
      commands := [",s/a/x/", ",p", "Q"]
      prints := ["xb", "b", "xc"]
    },
    { file := ["a", "b", "c"], commands := ["1,2s/a/x/", ".=", "Q"], prints := ["1"] },
    { file := ["a"], commands := ["s/a/b\\", "c/p", "Q"], prints := ["c"] },
    { file := ["a"], commands := ["s/a/x\\", "y\\", "z/", ",p", "Q"], prints := ["x", "y", "z"] },
    { commands := ["1s/o/0/", "2s//0/p", "Q"], prints := ["tw0"] },
    { commands := ["1s/o//", "p", "Q"], prints := ["ne"] },
    { commands := ["1s/o", "Q"], prints := ["?"], succeeds := false },
    { file := ["aa"], commands := ["s/a/x/gn", "Q"], prints := ["1\txx"] },
    { file := ["aa"], commands := ["s/a/x/2l", "Q"], prints := ["ax$"] },
    { file := ["a"], commands := ["s|a|x|p", "Q"], prints := ["x"] },
    { commands := ["1,2s/zzz/x/"], prints := ["?"], succeeds := false }],
  .basic [.display, .substitute] [
    { commands := ["1s/one//", "1l", "Q"], prints := ["$"] }],
  .compliance [.substitute] [
    { file := ["ab"], commands := ["s/\\(x\\)*a/[\\1]/p", "Q"], prints := ["[]b"] },
    { file := ["ab"], commands := ["s,a,\\,,p", "Q"], prints := [",b"] },
    { file := ["ab"], commands := ["s/a/x%/p", "Q"], prints := ["x%b"] },
    { file := ["ab"], commands := ["s/a/\\%/p", "Q"], prints := ["%b"] },
    { file := ["aaaa"], commands := ["s/a/x/9"], prints := ["?"], succeeds := false },
    { file := ["a/b"], commands := ["s/[/]/x/p", "Q"], prints := ["axb"] },
    { file := ["a"], commands := ["sxaxbxp", "Q"], prints := ["b"] },
    {
      file := ["abcdefghi"]
      commands := ["s/\\(a\\)\\(b\\)\\(c\\)\\(d\\)\\(e\\)\\(f\\)\\(g\\)\\(h\\)\\(i\\)/\\9\\1/p", "Q"]
      prints := ["ia"]
    }]]

public def globally : List (Group (List Session)) := [
  .basic [.global] [
    { commands := ["g/o/p"], prints := ["one", "two"] },
    { commands := ["g/o/"], prints := ["one", "two"] },
    { commands := ["v/o/p"], prints := ["three"] },
    { commands := ["g/t/d", ",p", "Q"], prints := ["one"] },
    { commands := ["g/o"], prints := ["one", "two"] },
    { commands := ["g,o,p"], prints := ["one", "two"] },
    { commands := ["2,3g/t/p"], prints := ["two", "three"] },
    { commands := ["1,2v/one/p"], prints := ["two"] },
    { commands := ["g/o/s/o/0/\\", "p", "Q"], prints := ["0ne", "tw0"] },
    { commands := ["g/t/a\\", "x", ",p", "Q"], prints := ["one", "two", "x", "three", "x"] },
    { commands := ["g/one/s//1/p", "Q"], prints := ["1"] },
    { commands := ["1", "g/zzz/p", ".="], prints := ["one", "1"] },
    { commands := ["g/o/p", ".="], prints := ["one", "two", "2"] },
    {
      file := ["a1", "a2", "a3", "a4"]
      commands := ["g/a/.+1d", ",p", "Q"]
      prints := ["a1", "a3"]
    },
    { commands := ["g/two/i\\", "x", ",p", "Q"], prints := ["one", "x", "two", "three"] },
    { commands := ["g/two/c\\", "x", ",p", "Q"], prints := ["one", "x", "three"] },
    {
      commands := ["g/o/a\\", "x\\", "y", ",p", "Q"]
      prints := ["one", "x", "y", "two", "x", "y", "three"]
    },
    { commands := ["g/o/s//0/", ",p", "Q"], prints := ["0ne", "tw0", "three"] },
    { commands := ["g/zzz/d", ",p"], prints := ["one", "two", "three"] },
    { commands := ["v/zzz/p"], prints := ["one", "two", "three"] },
    { file := ["a", "", "b"], commands := ["v/./d", "=", "Q"], prints := ["2"] },
    { commands := ["g/o/.="], prints := ["1", "2"] },
    { commands := ["g/one/+1p"], prints := ["two"] },
    { commands := ["g/one/.,+1p"], prints := ["one", "two"] },
    { commands := ["g/o/v/t/p"], prints := ["?"], succeeds := false },
    { commands := ["v/o"], prints := ["three"] },
    { commands := ["g/one/s/o/0/\\", "s/n/N/\\", "p", "Q"], prints := ["0Ne"] },
    { commands := ["g/o/", ".="], prints := ["one", "two", "2"] }],
  .basic [.move, .global] [
    { commands := ["g/o/m0", ",p", "Q"], prints := ["two", "one", "three"] },
    {
      commands := ["g/./t.", ",p", "Q"]
      prints := ["one", "one", "two", "two", "three", "three"]
    },
    { commands := ["g/one/j", ",p", "Q"], prints := ["onetwo", "three"] }],
  .basic [.display, .global] [
    { commands := ["g/o/n"], prints := ["1\tone", "2\ttwo"] },
    { commands := ["g/o/l"], prints := ["one$", "two$"] }],
  .basic [.marks, .global] [
    { commands := ["g/o/kx", "'x="], prints := ["2"] }],
  .compliance [.global] [
    { commands := ["g/two/a\\", "x\\", ".\\", "p", "Q"], prints := ["x"] },
    { commands := ["g/o/="], prints := ["3", "3"] },
    { commands := ["v/o/g/t/p"], prints := ["?"], succeeds := false },
    { onTerminal := true, commands := ["g/o/D", ".="], prints := ["?", "1"], checksExit := false },
    { commands := ["v,o,p"], prints := ["three"] }],
  .compliance [.move, .global] [
    { commands := ["g/^/m0", ",p", "Q"], prints := ["three", "two", "one"] }],
  .compliance [.shell, .global] [
    { commands := ["g/two/r !echo x", ",p", "Q"], prints := ["one", "two", "three", "x"] },
    { commands := ["g/two/.r !echo x", ",p", "Q"], prints := ["one", "two", "x", "three"] },
    { commands := ["g/o/w !cat"], prints := ["one", "two", "three", "one", "two", "three"] }],
  .compliance [.interactive] [
    { commands := ["g/o/G/t/"], prints := ["?"], succeeds := false }]]

public def interactively : List (Group (List Session)) := [
  .basic [.interactive] [
    { commands := ["G/o/", "", ""], prints := ["one", "two"] },
    { commands := ["G/o/", "p", "p"], prints := ["one", "one", "two", "two"] },
    {
      commands := ["G/o/", "s/o/0/", "&", ",p", "Q"]
      prints := ["one", "two", "0ne", "tw0", "three"]
    },
    { commands := ["V/o/", ""], prints := ["three"] },
    { commands := ["2,3G/t/", "", "1p"], prints := ["two", "three", "one"] },
    { commands := ["1", "G/zzz/", ".="], prints := ["one", "1"] },
    { commands := ["1", "G/o/", "d", "d", ",p", "Q"], prints := ["one", "one", "two", "three"] },
    { commands := ["G/o/", "", "", ".="], prints := ["one", "two", "2"] },
    { commands := ["G/o/", "1p", "", ".="], prints := ["one", "one", "two", "2"] },
    { commands := ["G/o/", "&"], prints := ["one", "?"], succeeds := false },
    { commands := ["G/o/", "p", "&"], prints := ["one", "one", "two", "two"] },
    { commands := ["G/o/", "g/x/p"], prints := ["one", "?"], succeeds := false },
    { commands := ["G/zzz/"] },
    { commands := ["1,2V/one/", ""], prints := ["two"] }],
  .basic [.display, .interactive] [
    { commands := ["G/o/", "n", ""], prints := ["one", "1\tone", "two"] }],
  .compliance [.interactive] [
    { commands := ["G/o/", "D"], prints := ["one", "?"], succeeds := false },
    { commands := ["G/o/", "+1d", ",p", "Q"], prints := ["one", "one", "three"] },
    { commands := ["G,o,", "", ""], prints := ["one", "two"] },
    { commands := ["G/o", "", ""], prints := ["one", "two"] }]]

public def expressions : List (Group (List Session)) := [
  .basic [.regex] [
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/ab*c/p", "//p", "//p", "//p", "//p"]
      prints := ["ac", "abc", "abbc", "abbbc", "ac"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/abb*c/p", "//p", "//p", "//p"]
      prints := ["abc", "abbc", "abbbc", "abc"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/a.c/p", "//p"]
      prints := ["abc", "abc"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/^a/p", "//p", "//p", "//p", "//p"]
      prints := ["ac", "abc", "abbc", "abbbc", "ac"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/c$/p", "//p", "//p", "//p", "//p"]
      prints := ["ac", "abc", "abbc", "abbbc", "ac"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/^abc$/p", "//p"]
      prints := ["abc", "abc"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/ab\\{2\\}c/p", "//p"]
      prints := ["abbc", "abbc"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/ab\\{2,\\}c/p", "//p", "//p"]
      prints := ["abbc", "abbbc", "abbc"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/ab\\{1,2\\}c/p", "//p", "//p"]
      prints := ["abc", "abbc", "abc"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/ab\\{0,1\\}c/p", "//p", "//p"]
      prints := ["ac", "abc", "ac"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/a.*c/p", "//p", "//p", "//p", "//p"]
      prints := ["ac", "abc", "abbc", "abbbc", "ac"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/^\\(ab\\)/p", "//p", "//p", "//p"]
      prints := ["abc", "abbc", "abbbc", "abc"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/x*/p", "//p", "//p", "//p", "//p", "//p"]
      prints := ["ac", "abc", "abbc", "abbbc", "xyz", "ac"]
    },
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/^....$/p", "//p"]
      prints := ["abbc", "abbc"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a\\.c/p", "//p"]
      prints := ["a.c", "a.c"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a\\*c/p", "//p"]
      prints := ["a*c", "a*c"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a^b/p", "//p"]
      prints := ["a^b", "a^b"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a$b/p", "//p"]
      prints := ["a$b", "a$b"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/\\[x\\]/p", "//p"]
      prints := ["[x]", "[x]"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a\\\\b/p", "//p"]
      prints := ["a\\b", "a\\b"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a[.]c/p", "//p"]
      prints := ["a.c", "a.c"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a[*]c/p", "//p"]
      prints := ["a*c", "a*c"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a[\\]b/p", "//p"]
      prints := ["a\\b", "a\\b"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a[-]b/p", "//p"]
      prints := ["a-b", "a-b"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a[$^]b/p", "//p", "//p"]
      prints := ["a^b", "a$b", "a^b"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/a[^.*]c/p", "//p"]
      prints := ["abc", "abc"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/\\^/p", "//p"]
      prints := ["a^b", "a^b"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/\\$/p", "//p"]
      prints := ["a$b", "a$b"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/^[a-c]*$/p", "//p"]
      prints := ["abc", "abc"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/^[^a-z]*$/p", "//p", "//p", "//p"]
      prints := ["ABC", "123", "_", "ABC"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/^[[:alpha:]]*$/p", "//p", "//p"]
      prints := ["abc", "ABC", "abc"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/[[:digit:]]/p", "//p", "//p"]
      prints := ["123", "a1", "123"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/^[[:alnum:]]*$/p", "//p", "//p", "//p", "//p"]
      prints := ["abc", "ABC", "123", "a1", "abc"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/[[:space:]]/p", "//p"]
      prints := ["a b", "a b"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/[[:upper:]]/p", "//p"]
      prints := ["ABC", "ABC"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/[[:lower:]]/p", "//p", "//p", "//p"]
      prints := ["abc", "a b", "a1", "abc"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/[[:punct:]]/p", "//p"]
      prints := ["_", "_"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/^[^[:alnum:]]$/p", "//p"]
      prints := ["_", "_"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/[[:digit:]_]/p", "//p", "//p", "//p"]
      prints := ["123", "_", "a1", "123"]
    },
    {
      file := ["abab", "abba", "aa"]
      commands := ["/\\(ab\\)\\1/p", "//p"]
      prints := ["abab", "abab"]
    },
    {
      file := ["abab", "abba", "aa"]
      commands := ["/\\(.\\)\\1/p", "//p", "//p"]
      prints := ["abba", "aa", "abba"]
    },
    {
      file := ["abab", "abba", "aa"]
      commands := ["/^\\(.\\)\\(.\\)\\2\\1$/p", "//p"]
      prints := ["abba", "abba"]
    },
    {
      file := ["abab", "abba", "aa"]
      commands := ["/^\\(ab\\)*$/p", "//p"]
      prints := ["abab", "abab"]
    },
    {
      file := ["abab", "abba", "aa"]
      commands := ["/^\\(a\\(b\\)\\)\\2/p", "//p"]
      prints := ["abba", "abba"]
    },
    {
      file := ["abab", "abba", "aa"]
      commands := ["/^\\(ab\\)\\{2\\}$/p", "//p"]
      prints := ["abab", "abab"]
    },
    { file := ["a", "", "b"], commands := ["/^$/p", "//p"], prints := ["", ""] },
    {
      file := ["a+b", "a?b", "a|b", "(a)"]
      commands := ["/a+b/p", "//p"]
      prints := ["a+b", "a+b"]
    },
    {
      file := ["a+b", "a?b", "a|b", "(a)"]
      commands := ["/a|b/p", "//p"]
      prints := ["a|b", "a|b"]
    },
    {
      file := ["a+b", "a?b", "a|b", "(a)"]
      commands := ["/(a)/p", "//p"]
      prints := ["(a)", "(a)"]
    },
    {
      file := ["a+b", "a?b", "a|b", "(a)"]
      commands := ["/a?b/p", "//p"]
      prints := ["a?b", "a?b"]
    },
    { file := ["a/b", "ab"], commands := ["/a\\/b/p", "//p"], prints := ["a/b", "a/b"] },
    { file := ["a/b", "ab"], commands := ["/a[/]b/p", "//p"], prints := ["a/b", "a/b"] },
    { file := ["ab", "aB"], commands := ["/aB/p", "//p"], prints := ["aB", "aB"] }],
  .compliance [.regex] [
    {
      file := ["ac", "abc", "abbc", "abbbc", "xyz"]
      commands := ["/ab\\{0\\}c/p", "//p"]
      prints := ["ac", "ac"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/[]]/p", "//p"]
      prints := ["[x]", "[x]"]
    },
    {
      file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
      commands := ["/[[]/p", "//p"]
      prints := ["[x]", "[x]"]
    },
    { file := ["*a", "a", "b*"], commands := ["/^*a/p", "//p"], prints := ["*a", "*a"] },
    { file := ["*a", "a", "b*"], commands := ["/*a/p", "//p"], prints := ["*a", "*a"] },
    { file := ["*a", "a", "b*"], commands := ["/\\(*a\\)/p", "//p"], prints := ["*a", "*a"] },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/[[:blank:]]/p", "//p"]
      prints := ["a b", "a b"]
    },
    {
      file := ["abc", "ABC", "123", "a b", "_", "a1"]
      commands := ["/^[[:xdigit:]]*$/p", "//p", "//p", "//p", "//p"]
      prints := ["abc", "ABC", "123", "a1", "abc"]
    },
    {
      file := ["a\x01b", "ab"]
      commands := ["/[[:cntrl:]]/p", "//p"]
      prints := ["a\x01b", "a\x01b"]
    },
    { file := ["\x01", "a"], commands := ["/[[:print:]]/p", "//p"], prints := ["a", "a"] },
    { file := [" ", "a"], commands := ["/[[:graph:]]/p", "//p"], prints := ["a", "a"] },
    { file := ["a-b", "ab", "a]b"], commands := ["/[[.-.]]/p", "//p"], prints := ["a-b", "a-b"] },
    {
      file := ["a-b", "ab", "a]b"]
      commands := ["/a[[=-=]]b/p", "//p"]
      prints := ["a-b", "a-b"]
    },
    {
      file := ["a-b", "ab", "a]b"]
      commands := ["/a[]-]b/p", "//p", "//p"]
      prints := ["a-b", "a]b", "a-b"]
    },
    { file := ["a-b", "ab", "a]b"], commands := ["/a[^]-]*b/p", "//p"], prints := ["ab", "ab"] },
    { file := ["a{2}", "aa"], commands := ["/a{2}/p", "//p"], prints := ["a{2}", "a{2}"] }]]

public def invalidExpressions : List (Group (List Session)) := [
  .basic [.regex] [
    { commands := ["/[a/p"], prints := ["?"], succeeds := false },
    { commands := ["/\\(a/p"], prints := ["?"], succeeds := false },
    { commands := ["/a\\)/p"], prints := ["?"], succeeds := false },
    { commands := ["/a\\{1/p"], prints := ["?"], succeeds := false },
    { commands := ["/a\\/p"], prints := ["?"], succeeds := false }],
  .compliance [.regex] [
    { commands := ["/a\\{2,1\\}/p"], prints := ["?"], succeeds := false },
    { commands := ["/[b-a]/p"], prints := ["?"], succeeds := false },
    { commands := ["/[[:nope:]]/p"], prints := ["?"], succeeds := false },
    { commands := ["/\\(a\\)\\2/p"], prints := ["?"], succeeds := false }]]

public def regexErrorMessages : List (Group (List Session)) := [
  .basic [.help, .regex] [
    { commands := ["H", "/zzz/p"], prints := ["?", "No match"], succeeds := false },
    { commands := ["H", "//p"], prints := ["?", "No previous pattern"], succeeds := false },
    { commands := ["H", "/[/p"], prints := ["?", "Unbalanced brackets ([])"], succeeds := false }],
  .basic [.help, .substitute] [
    { commands := ["H", "s/zzz/x/"], prints := ["?", "No match"], succeeds := false },
    { commands := ["H", "s/"], prints := ["?", "Missing pattern delimiter"], succeeds := false },
    {
      commands := ["H", "1s/o/%/"]
      prints := ["?", "No previous substitution"]
      succeeds := false
    }],
  .basic [.help, .global] [
    { commands := ["H", "g"], prints := ["?", "Invalid pattern delimiter"], succeeds := false },
    {
      commands := ["H", "g/o/g/o/p"]
      prints := ["?", "Cannot nest global commands"]
      succeeds := false
    }]]

public def strictly : List (Group (List Session)) := [
  .beyondGnu [.save] [
    { commands := ["1d", "D", "w"], prints := ["?"], succeeds := false }],
  .beyondGnu [.look] [
    { commands := ["D", "1p"], prints := ["?"], succeeds := false },
    { onTerminal := true, commands := ["D", "1p", "q"], prints := ["?", "one"] },
    { onTerminal := true, commands := ["D"], prints := ["?"] },
    { options := ["-s", "-p", ""], commands := ["p"], prints := ["three"] },
    {
      setup := "chmod 000 file"
      commands := ["=", "Q"]
      prints := ["0"]
      leavesIn := "nothing"
      leavesNothing := true
      diagnoses := true
      succeeds := false
    }],
  .beyondGnu [.substitute] [
    { commands := ["s/e*/X/gp", "Q"], prints := ["XtXhXrX"] },
    { file := ["abc"], commands := ["s/x*/-/gp", "Q"], prints := ["-a-b-c-"] }],
  .beyondGnu [.robustness] [
    {
      onTerminal := true
      commands := ["D\n1p", "2p", "q"]
      prints := ["?", "two"]
      checksExit := false
    },
    {
      onTerminal := true
      commands := [.unterminated "\x03", "p", "q"]
      prints := ["?", "three"]
    },
    { commands := ["1", .signal "INT", "p"], prints := ["one", "?", "one"] }]]

end Sessions
