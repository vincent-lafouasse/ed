-- Written by Claude.

module

public import Tests.Integration.Session

namespace Sessions

public def startAndQuit : List Session := [
  { commands := [] },
  { commands := ["q"] },
  { commands := ["Q"] },
  { options := [], commands := ["q"], prints := ["14"] },
  { file := [], options := [], commands := ["q"], prints := ["0"] },
  { options := ["-s", "-p", "> "], commands := ["q"], prints := ["> "], endsAtPrompt := true },
  { operands := [], commands := ["="], prints := ["0"] },
  { options := ["-s", "--"], commands := [",p"], prints := ["one", "two", "three"] },
  {
    setup := "mv file 'a b'"
    operands := ["a b"]
    commands := [",p"]
    prints := ["one", "two", "three"]
    leavesNothing := true
  },
  {
    setup := "mv file ./-s"
    options := []
    operands := ["--", "-s"]
    commands := [",p"]
    filter := "tail -n +2"
    prints := ["one", "two", "three"]
    leavesNothing := true
  },
  { options := ["-p", "> ", "-s"], commands := ["q"], prints := ["> "], endsAtPrompt := true },
  { setup := "rm file", commands := ["Q"], leavesNothing := true, diagnoses := true },
  { setup := "rm file", commands := ["a", "x", ".", "w", "q"], leaves := ["x"], diagnoses := true },
  {
    setup := "rm file && mkdir file"
    commands := ["=", "Q"]
    prints := ["0"]
    leavesIn := "nothing"
    leavesNothing := true
    diagnoses := true
    succeeds := false
  }]

public def printing : List Session := [
  { commands := ["p"], prints := ["three"] },
  { commands := [",p"], prints := ["one", "two", "three"] },
  { commands := ["2p"], prints := ["two"] },
  { commands := ["1,2p"], prints := ["one", "two"] },
  { commands := ["2", "p"], prints := ["two", "two"] },
  { commands := ["1", ""], prints := ["one", "two"] },
  { commands := ["2", ";p"], prints := ["two", "two", "three"] },
  { commands := ["1;+1p"], prints := ["one", "two"] },
  { commands := ["1p", "+p", "-p"], prints := ["one", "two", "one"] },
  { commands := [",n"], prints := ["1\tone", "2\ttwo", "3\tthree"] },
  { commands := ["2l"], prints := ["two$"] },
  { file := ["a\tb\\c"], commands := ["l"], prints := ["a\\tb\\\\c$"] },
  { commands := ["3,1,2p"], prints := ["one", "two"] },
  { file := ["a$b"], commands := ["$l"], prints := ["a\\$b$"] },
  { file := ["\x01"], commands := ["l"], prints := ["\\001$"] },
  { file := ["\x07\x08\x0c\r\x0b"], commands := ["l"], prints := ["\\a\\b\\f\\r\\v$"] },
  { file := ["one", "", "three"], commands := [",p"], prints := ["one", "", "three"] },
  { file := ["one", "", "three"], commands := [",l"], prints := ["one$", "$", "three$"] },
  { file := ["", ""], commands := [",n"], prints := ["1\t", "2\t"] },
  { file := ["a b"], commands := ["l"], prints := ["a b$"] },
  { file := ["\x7f"], commands := ["l"], prints := ["\\177$"] },
  { file := ["é"], commands := ["l"], prints := ["\\303\\251$"] },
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
  },
  { file := ["é"], commands := ["p"], prints := ["é"] },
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
  },
  {
    file := ["xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"]
    commands := ["p"]
    prints := ["xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"]
  },
  { commands := ["9-7p"], prints := ["two"] },
  { commands := ["1-3+4p"], prints := ["two"] },
  { commands := ["1++p"], prints := ["three"] },
  { commands := ["$--p"], prints := ["one"] },
  { commands := ["1 +1p"], prints := ["two"] },
  { commands := [" 1 , 2 p"], prints := ["one", "two"] },
  { commands := ["2,p"], prints := ["two"] },
  { commands := [",2p"], prints := ["one", "two"] },
  { commands := ["1", ";p"], prints := ["one", "one", "two", "three"] },
  { commands := ["1;2;3p"], prints := ["two", "three"] },
  { commands := ["+0p"], prints := ["three"] },
  { commands := ["007-5p"], prints := ["two"] }]

public def scrolling : List Session := [
  { commands := ["1z"], prints := ["one", "two", "three"] },
  { commands := ["1", "z"], prints := ["one", "two", "three"] },
  { commands := ["1z2"], prints := ["one", "two"] },
  { commands := ["1z2", ".="], prints := ["one", "two", "2"] },
  { commands := ["1z2", "z"], prints := ["one", "two", "three"] },
  { commands := ["2z9"], prints := ["two", "three"] },
  { commands := ["1z2n"], prints := ["1\tone", "2\ttwo"] },
  { commands := ["z"], prints := ["?"], succeeds := false }]

public def helping : List Session := [
  { commands := ["H"] },
  { commands := ["h"] },
  { commands := ["H", "H", "D"], prints := ["?"], succeeds := false },
  { commands := ["Hp"], prints := ["three"] },
  { commands := ["hn"], prints := ["3\tthree"] }]

public def prompting : List Session := [
  { commands := ["P"], prints := ["*"], endsAtPrompt := true },
  { commands := ["P", "P"], prints := ["*"], endsAtPrompt := true },
  { commands := ["P", "p", "q"], prints := ["*three", "*"], endsAtPrompt := true },
  { options := ["-s", "-p", "> "], commands := ["P", "p"], prints := ["> three"] },
  {
    options := ["-s", "-p", "> "]
    commands := ["a", "x", ".", "p", "Q"]
    prints := ["> > x", "> "]
    endsAtPrompt := true
  },
  { commands := ["P", "a", "x", ".", "p", "Q"], prints := ["**x", "*"], endsAtPrompt := true },
  {
    options := ["-s", "-p", "> "]
    commands := ["D", "Q"]
    prints := ["> ?", "> "]
    endsAtPrompt := true
    succeeds := false
  },
  {
    options := ["-s", "-p", "> "]
    commands := ["P", "P", "p", "Q"]
    prints := ["> > three", "> "]
    endsAtPrompt := true
  },
  { commands := ["Pp", "Q"], prints := ["three", "*"], endsAtPrompt := true },
  { options := ["-s", "-p", "é "], commands := ["q"], prints := ["é "], endsAtPrompt := true }]

public def lineNumbers : List Session := [
  { commands := ["="], prints := ["3"] },
  { commands := ["1", "="], prints := ["one", "3"] },
  { commands := ["1", ".="], prints := ["one", "1"] },
  { commands := ["1,2p", ".="], prints := ["one", "two", "2"] },
  { file := [], commands := ["="], prints := ["0"] },
  {
    setup := "seq 100000 > file"
    commands := ["$="]
    prints := ["100000"]
    leavesIn := "nothing"
    leavesNothing := true
  },
  { commands := ["1,$="], prints := ["3"] },
  { commands := ["/two/="], prints := ["2"] },
  { commands := ["=p"], prints := ["3", "three"] }]

public def errors : List Session := [
  { commands := ["D"], prints := ["?"], succeeds := false },
  { commands := ["4p"], prints := ["?"], succeeds := false },
  { commands := ["0p"], prints := ["?"], succeeds := false },
  { commands := ["2,1p"], prints := ["?"], succeeds := false },
  { commands := ["'ap"], prints := ["?"], succeeds := false },
  { commands := ["1q"], prints := ["?"], succeeds := false },
  { file := [], commands := ["p"], prints := ["?"], succeeds := false },
  { commands := ["kA"], prints := ["?"], succeeds := false },
  { commands := ["k"], prints := ["?"], succeeds := false },
  { commands := ["1z0"], prints := ["?"], succeeds := false },
  { commands := ["wfile"], prints := ["?"], succeeds := false },
  { commands := ["1,3m2"], prints := ["?"], succeeds := false },
  { commands := ["3m9"], prints := ["?"], succeeds := false },
  { commands := ["1h"], prints := ["?"], succeeds := false },
  { file := [], commands := ["c"], prints := ["?"], succeeds := false },
  { file := [], commands := ["1i"], prints := ["?"], succeeds := false },
  { file := [], commands := ["j"], prints := ["?"], succeeds := false },
  { file := [], commands := ["kx"], prints := ["?"], succeeds := false },
  { file := [], commands := ["m0"], prints := ["?"], succeeds := false },
  { file := [], commands := ["t0"], prints := ["?"], succeeds := false },
  { file := [], commands := ["s/a/b/"], prints := ["?"], succeeds := false },
  { file := [], commands := ["z"], prints := ["?"], succeeds := false },
  { file := [], commands := [""], prints := ["?"], succeeds := false },
  { commands := ["3", ""], prints := ["three", "?"], succeeds := false },
  { commands := ["1", "9p", ".="], prints := ["one", "?", "1"], succeeds := false },
  { commands := ["1-2p"], prints := ["?"], succeeds := false },
  { commands := ["-9p"], prints := ["?"], succeeds := false },
  { commands := ["+p"], prints := ["?"], succeeds := false },
  { commands := ["$+1p"], prints := ["?"], succeeds := false },
  { commands := ["1,9p"], prints := ["?"], succeeds := false },
  { commands := ["1;9p"], prints := ["?"], succeeds := false },
  { commands := ["9;1p"], prints := ["?"], succeeds := false },
  { commands := ["1,'zp"], prints := ["?"], succeeds := false },
  { commands := ["'"], prints := ["?"], succeeds := false },
  { commands := ["'1p"], prints := ["?"], succeeds := false },
  { commands := ["a1"], prints := ["?"], succeeds := false },
  { commands := ["qq"], prints := ["?"], succeeds := false },
  { commands := ["1P"], prints := ["?"], succeeds := false },
  { commands := ["1u"], prints := ["?"], succeeds := false },
  { commands := ["1H"], prints := ["?"], succeeds := false },
  { commands := ["1Q"], prints := ["?"], succeeds := false },
  { commands := ["1e"], prints := ["?"], succeeds := false },
  { commands := ["1f"], prints := ["?"], succeeds := false },
  { commands := ["1!true"], prints := ["?"], succeeds := false },
  { commands := ["pz"], prints := ["?"], succeeds := false },
  { commands := ["p1"], prints := ["?"], succeeds := false },
  { commands := ["=x"], prints := ["?"], succeeds := false },
  { commands := ["1,2,3q"], prints := ["?"], succeeds := false },
  { commands := ["m"], prints := ["?"], succeeds := false },
  { commands := ["mx"], prints := ["?"], succeeds := false },
  { commands := ["1mz"], prints := ["?"], succeeds := false },
  { commands := ["é"], prints := ["?"], succeeds := false },
  { commands := ["1 2 3 4p"], prints := ["?"], succeeds := false },
  { commands := ["9p"], prints := ["?"], succeeds := false },
  { commands := ["9p", "1p"], prints := ["?", "one"], succeeds := false }]

public def explanations : List Session := [
  { commands := ["D", "h"], prints := ["?", "Unknown command"], succeeds := false },
  {
    commands := ["D", "h", "h"]
    prints := ["?", "Unknown command", "Unknown command"]
    succeeds := false
  },
  { commands := ["D", "1p", "h"], prints := ["?", "one", "Unknown command"], succeeds := false },
  { commands := ["4p", "D", "h"], prints := ["?", "?", "Unknown command"], succeeds := false },
  { commands := ["D", "hp"], prints := ["?", "Unknown command", "three"], succeeds := false },
  { commands := ["D", "H"], prints := ["?", "Unknown command"], succeeds := false },
  {
    commands := ["D", "H", "4p"]
    prints := ["?", "Unknown command", "?", "Invalid address"]
    succeeds := false
  },
  { commands := ["D", "H", "H", "4p"], prints := ["?", "Unknown command", "?"], succeeds := false },
  {
    commands := ["H", "D", "4p"]
    prints := ["?", "Unknown command", "?", "Invalid address"]
    succeeds := false
  },
  {
    commands := ["H", "D", "h"]
    prints := ["?", "Unknown command", "Unknown command"]
    succeeds := false
  },
  {
    commands := ["1d", "q", "h", "q"]
    prints := ["?", "Warning: buffer modified"]
    succeeds := false
  }]

public def errorMessages : List Session := [
  { commands := ["H", "D"], prints := ["?", "Unknown command"], succeeds := false },
  { commands := ["H", "4p"], prints := ["?", "Invalid address"], succeeds := false },
  { commands := ["H", "0p"], prints := ["?", "Invalid address"], succeeds := false },
  { commands := ["H", "2,1p"], prints := ["?", "Invalid address"], succeeds := false },
  { commands := ["H", "'ap"], prints := ["?", "Invalid address"], succeeds := false },
  { commands := ["H", "1m9"], prints := ["?", "Invalid address"], succeeds := false },
  { commands := ["H", "'Ap"], prints := ["?", "Invalid mark character"], succeeds := false },
  { commands := ["H", "kA"], prints := ["?", "Invalid mark character"], succeeds := false },
  { commands := ["H", "1q"], prints := ["?", "Unexpected address"], succeeds := false },
  { commands := ["H", "1h"], prints := ["?", "Unexpected address"], succeeds := false },
  { commands := ["H", "1e file"], prints := ["?", "Unexpected address"], succeeds := false },
  { commands := ["H", "pq"], prints := ["?", "Invalid command suffix"], succeeds := false },
  { commands := ["H", "k"], prints := ["?", "Invalid command suffix"], succeeds := false },
  { commands := ["H", "1z0"], prints := ["?", "Invalid command suffix"], succeeds := false },
  { commands := ["H", "1s/o/0/x"], prints := ["?", "Invalid command suffix"], succeeds := false },
  { commands := ["H", "wfile"], prints := ["?", "Unexpected command suffix"], succeeds := false },
  { commands := ["H", "1,3m2"], prints := ["?", "Invalid destination"], succeeds := false },
  { commands := ["H", "u"], prints := ["?", "Nothing to undo"], succeeds := false },
  { commands := ["H", "!!"], prints := ["?", "No previous command"], succeeds := false },
  { commands := ["H", "e nofile"], prints := ["?", "Cannot open input file"], diagnoses := true, succeeds := false },
  { commands := ["H", "r nofile"], prints := ["?", "Cannot open input file"], diagnoses := true, succeeds := false },
  { commands := ["H", "w nodir/x"], prints := ["?", "Cannot open output file"], diagnoses := true, succeeds := false },
  { file := [], commands := ["H", "p"], prints := ["?", "Invalid address"], succeeds := false },
  {
    operands := []
    commands := ["H", "f"]
    prints := ["?", "No current filename"]
    succeeds := false
  },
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
  },
  {
    commands := ["H", "1d", "e file", "q"]
    prints := ["?", "Warning: buffer modified"]
    succeeds := false
  }]

public def deleting : List Session := [
  { commands := ["2d", ",p", "Q"], prints := ["one", "three"] },
  { commands := ["1,2d", ",p", "Q"], prints := ["three"] },
  { commands := ["1d", ".=", "Q"], prints := ["1"] },
  { commands := ["$d", ".=", "Q"], prints := ["2"] },
  { commands := [",d", "=", "Q"], prints := ["0"] },
  { commands := ["1dp", "Q"], prints := ["two"] },
  { commands := ["2dn", "Q"], prints := ["2\tthree"] },
  { commands := ["2dp", "Q"], prints := ["three"] },
  { commands := ["1,2dl", "Q"], prints := ["three$"] },
  { commands := [",d", "w"], leaves := [] },
  { commands := ["1,2,3d", ",p", "Q"], prints := ["one"] },
  { commands := ["2ka", "'ad", ",p", "Q"], prints := ["one", "three"] }]

public def inserting : List Session := [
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
  { commands := ["1ap", "x", ".", "Q"], prints := ["x"] },
  { commands := ["a", "x", ".", ",p", "Q"], prints := ["one", "two", "three", "x"] },
  { commands := ["2an", "x", ".", "Q"], prints := ["3\tx"] },
  { commands := ["2ip", "x", ".", "Q"], prints := ["x"] },
  { commands := ["1,2cl", "x", ".", "Q"], prints := ["x$"] },
  {
    commands := ["a", "p", "q", "Q", ".", ",p", "Q"]
    prints := ["one", "two", "three", "p", "q", "Q"]
  },
  { commands := ["a", ". ", ".. ", ".", "4,$p", "Q"], prints := [". ", ".. "] },
  { commands := ["a", "\\", ".", "$p", "Q"], prints := ["\\"] },
  { commands := ["1c", "x", ".", "2c", "y", ".", ",p", "Q"], prints := ["x", "y", "three"] },
  { commands := [",c", "x", ".", ",p", "Q"], prints := ["x"] },
  { commands := ["a", "é", ".", "$p", "Q"], prints := ["é"] },
  { commands := ["a", ".", "p"], prints := ["three"] }]

public def rearranging : List Session := [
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
  { commands := ["1,2jp", "Q"], prints := ["onetwo"] },
  { commands := ["1,2m0", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["1m.", ",p", "Q"], prints := ["two", "three", "one"] },
  { commands := ["1t0p", "Q"], prints := ["one"] },
  { commands := ["1m2n", "Q"], prints := ["2\tone"] },
  { commands := ["1t2l", "Q"], prints := ["one$"] },
  { commands := ["2,3jl", "Q"], prints := ["twothree$"] },
  { commands := ["1,2m$", ",p", "Q"], prints := ["three", "one", "two"] },
  { commands := ["3ka", "1m'a", ",p", "Q"], prints := ["two", "three", "one"] },
  { commands := ["1", "m+1", ",p", "Q"], prints := ["one", "two", "one", "three"] },
  { commands := ["1t$-1", ",p", "Q"], prints := ["one", "two", "one", "three"] },
  { commands := [",t0", ",p", "Q"], prints := ["one", "two", "three", "one", "two", "three"] },
  { commands := ["1,3m1+2", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["j"], prints := ["?"], succeeds := false },
  { commands := [",j", ",p", "Q"], prints := ["onetwothree"] },
  { commands := ["1,2j", "s/n/&/p", "Q"], prints := ["onetwo"] }]

public def currentLines : List Session := [
  { commands := ["1", "2a", ".", ".="], prints := ["one", "2"] },
  { commands := ["1,2c", "x", "y", ".", ".=", "Q"], prints := ["2"] },
  { commands := ["2c", ".", ".=", "Q"], prints := ["2"] },
  { commands := ["$c", ".", ".=", "Q"], prints := ["2"] },
  { commands := ["2i", "x", "y", ".", ".=", "Q"], prints := ["3"] },
  { commands := ["2i", ".", ".="], prints := ["2"] },
  { commands := ["1", "2ka", ".="], prints := ["one", "1"] },
  { commands := ["1,2l", ".="], prints := ["one$", "two$", "2"] },
  { commands := ["1,2n", ".="], prints := ["1\tone", "2\ttwo", "2"] },
  { commands := ["1", "$=", ".="], prints := ["one", "3", "1"] },
  { commands := ["1r file", ".=", "Q"], prints := ["4"] },
  { commands := ["1", "w", ".="], prints := ["one", "1"] },
  { commands := ["1", "f", ".="], prints := ["one", "file", "1"] },
  { commands := ["1", "!true", ".="], prints := ["one", "1"] },
  { commands := ["1", "H", ".="], prints := ["one", "1"] },
  { commands := ["1", "2j", ".="], prints := ["one", "1"] },
  { commands := ["1", "e file", ".="], prints := ["one", "3"] }]

public def afterwards : List Session := [
  { commands := ["g/o/+1p", ".="], prints := ["two", "three", "3"] },
  { commands := ["G/o/", ".=", ".=", ".="], prints := ["one", "1", "two", "2", "2"] },
  { commands := ["1", "D", ".="], prints := ["one", "?", "1"], succeeds := false },
  { commands := ["1", "h", ".="], prints := ["one", "1"] },
  { commands := ["1", "r !true", ".="], prints := ["one", "3"] },
  { commands := ["1", "e !echo x", ".="], prints := ["one", "1"] },
  { commands := ["1", "E file", ".="], prints := ["one", "3"] },
  { commands := ["1", "1,2w other", ".="], prints := ["one", "1"] },
  { commands := ["2,3j", ".=", "Q"], prints := ["2"] },
  {
    commands := ["3s/t/x/", "1", "2s/zzz/x/", ".=", "Q"]
    prints := ["one", "?", "1"]
    succeeds := false
  },
  { commands := ["1a", ".", ".="], prints := ["1"] },
  { commands := [",d", ".=", "Q"], prints := ["0"] },
  { commands := [",c", ".", ".=", "Q"], prints := ["0"] },
  { commands := ["1t0", ".=", "Q"], prints := ["1"] },
  { commands := ["2m0", ".=", "Q"], prints := ["1"] },
  { commands := ["0r file", ".=", "Q"], prints := ["3"] },
  { commands := ["1z2", ".="], prints := ["one", "two", "2"] },
  { commands := ["1", "", ".="], prints := ["one", "two", "2"] }]

public def marking : List Session := [
  { commands := ["2ka", "'ap"], prints := ["two"] },
  { commands := ["1ka", "3kb", "'a,'bp"], prints := ["one", "two", "three"] },
  { commands := ["3ka", "1d", "'a=", "Q"], prints := ["2"] },
  { commands := ["1ka", "1m$", "'a=", "Q"], prints := ["3"] },
  { commands := ["2ka", "2d", "'ap", "Q"], prints := ["?"], succeeds := false },
  { commands := ["1ka", "2ka", "'ap"], prints := ["two"] },
  { commands := ["1kap"], prints := ["three"] },
  { commands := ["1ka", "E file", "'ap"], prints := ["?"], succeeds := false },
  { commands := ["2ka", "'a-1p", "'a+1p"], prints := ["one", "three"] },
  { commands := ["2ka", "1t0", "'a=", "Q"], prints := ["3"] },
  {
    commands := ["1ka", "1kb", "1kc", "1kd", "1ke", "1kf", "1kg", "1kh", "1ki", "1kj", "1kk", "1kl", "1km", "1kn", "1ko", "1kp", "1kq", "1kr", "1ks", "1kt", "1ku", "1kv", "1kw", "1kx", "1ky", "1kz", "'ap", "'mp", "'zp"]
    prints := ["one", "one", "one"]
  },
  { commands := ["1ka", "1t$", "'a=", "Q"], prints := ["1"] },
  { commands := ["2ka", "0a", "x", ".", "'a=", "Q"], prints := ["3"] },
  { commands := ["1ka", "3kb", "'a;'bp"], prints := ["one", "two", "three"] },
  { commands := ["1ka", "3kb", "'b,'ap"], prints := ["?"], succeeds := false },
  { commands := ["2ka", "2c", "x", ".", "'ap", "Q"], prints := ["?"], succeeds := false },
  { commands := ["2kan"], prints := ["3\tthree"] }]

public def undoing : List Session := [
  { commands := ["2d", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["1,2j", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["a", "x", ".", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["1", "2d", "u", ".=", "Q"], prints := ["one", "1"] },
  { commands := ["2c", "x", ".", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["1i", "x", ".", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["1m$", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["1t$", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["r file", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["1s/o/0/", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["g/o/d", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["2d", "u", "u", ",p", "Q"], prints := ["one", "three"] },
  { commands := ["1d", "2d", "u", ",p", "Q"], prints := ["two", "three"] },
  { commands := ["u"], prints := ["?"], succeeds := false },
  { commands := ["g/o/s/o/0/", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["v/o/d", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  {
    commands := ["G/o/", "d", "d", "u", ",p", "Q"]
    prints := ["one", "two", "one", "two", "three"]
  },
  { commands := ["V/o/", "d", "u", ",p", "Q"], prints := ["three", "one", "two", "three"] },
  { commands := ["3c", "x", "y", ".", "u", ".=", "Q"], prints := ["3"] },
  {
    commands := ["2d", "p", "1ka", "=", "u", ",p", "Q"]
    prints := ["three", "2", "one", "two", "three"]
  },
  { commands := ["1m$", "un", "Q"], prints := ["3\tthree"] },
  { commands := [",d", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["2d", "u", "u", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["a", "x", ".", "u", "w"] }]

public def unsavedChanges : List Session := [
  { commands := ["1d", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["1d", "e file", "e file"], prints := ["?"], succeeds := false },
  { commands := ["1d"], prints := ["?"], succeeds := false },
  { commands := ["1d", "q", "1d", "q", "q"], prints := ["?", "?"], succeeds := false },
  { commands := ["1d", "w", "q"], leaves := ["two", "three"] },
  { commands := ["1d", "w other", "q"] },
  { commands := ["1d", "1w other", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["1d", "w !true", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["a", ".", "q"] },
  { commands := ["1s/o/o/", "Q"] },
  { commands := ["1s/o/o/", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["1m0", "1m$", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["r file", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["1t.", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["1,2j", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["1d", "E file", "1d", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["1d", "E file", "q"] },
  { commands := ["1ka", "q"] },
  { commands := ["1d", "1,$w other", "q"] },
  { commands := ["1d", "e", "q"], prints := ["?"], succeeds := false },
  { commands := ["1d", "q", "p", "q"], prints := ["?", "two"], succeeds := false },
  { commands := ["g/o/d", "q", "q"], prints := ["?"], succeeds := false },
  { commands := ["1d", .unterminated "q"], prints := ["?"], succeeds := false },
  { commands := ["i", ".", "q"] }]

public def unfinishedInput : List Session := [
  { commands := ["a", "x"], prints := ["?"], succeeds := false },
  { commands := ["1c", "x"], prints := ["?"], succeeds := false },
  { commands := ["2i", "x", "y"], prints := ["?"], succeeds := false }]

public def files : List Session := [
  { commands := ["w"] },
  { commands := ["2d", "w"], leaves := ["one", "three"] },
  { commands := ["1d", "Q"] },
  { commands := ["a", "four", ".", "w", "q"], leaves := ["one", "two", "three", "four"] },
  { options := [], commands := ["w"], prints := ["14", "14"] },
  { commands := ["f"], prints := ["file"] },
  { commands := ["f other", "f"], prints := ["other", "other"] },
  { commands := ["w other", "r other", ",p", "Q"], prints := ["one", "two", "three", "one", "two", "three"] },
  { commands := ["0r file", ".=", "Q"], prints := ["3"] },
  { commands := ["1d", "E file", ",p"], prints := ["one", "two", "three"] },
  { commands := ["w other", "e other", "f"], prints := ["other"] },
  { commands := ["1d", ".w other", "r other", ",p", "Q"], prints := ["two", "three", "two"] },
  { commands := ["w other", "f"], prints := ["file"] },
  { commands := ["r nofile"], prints := ["?"], diagnoses := true, succeeds := false },
  { commands := ["e nofile"], prints := ["?"], diagnoses := true, succeeds := false },
  { options := [], commands := ["1w other", "r other", "Q"], prints := ["14", "4", "4"] },
  { options := [], commands := ["e file"], prints := ["14", "14"] },
  { file := [], commands := ["w"], leaves := [] },
  { commands := ["e file", "1p"], prints := ["one"] },
  { operands := [], commands := ["f"], prints := ["?"], succeeds := false },
  { operands := [], commands := ["w"], prints := ["?"], succeeds := false },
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
  { commands := ["w !cat"], prints := ["one", "two", "three"] },
  { commands := ["e !echo hi", "p"], prints := ["hi"] },
  { commands := ["f a b", "f"], prints := ["a b", "a b"] },
  { commands := ["w a b", "e a b", ",p"], prints := ["one", "two", "three"] },
  { commands := ["e  file", "p"], prints := ["three"] },
  {
    setup := "printf 'one\\ntwo\\nthree' > file"
    options := ["-s"]
    commands := ["w"]
    leaves := ["one", "two", "three"]
  },
  {
    setup := "printf 'one\\ntwo\\nthree' > file"
    commands := [",p"]
    filter := "cat"
    prints := ["one", "two", "three"]
    leavesIn := "nothing"
    leavesNothing := true
  },
  { file := ["é"], options := [], commands := ["q"], prints := ["3"] },
  {
    setup := "rm file; printf '%099d\\n' 0 > file"
    options := []
    commands := ["q"]
    prints := ["100"]
    leavesIn := "nothing"
    leavesNothing := true
  },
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
  { options := [], commands := ["1w !cat"], prints := ["14", "one", "4"] },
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
    setup := "chmod 444 file"
    commands := ["1w"]
    prints := ["?"]
    diagnoses := true
    succeeds := false
  },
  { commands := ["1,2w other", "r other", "=", "Q"], prints := ["5"] },
  { commands := ["1w other", "2w other", "e other", ",p"], prints := ["two"] },
  { commands := ["w other"], leavesIn := "other" },
  { commands := ["1w other", "f"], prints := ["file"], leaves := ["one"], leavesIn := "other" },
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
  { commands := ["1d", "E", ",p"], prints := ["one", "two", "three"] },
  { commands := ["1d", "w", "e", ",p"], prints := ["two", "three"], leaves := ["two", "three"] },
  { commands := ["E other", "f"], prints := ["?", "other"], diagnoses := true, succeeds := false },
  {
    setup := "mkdir x"
    commands := ["e other"]
    prints := ["?"]
    diagnoses := true
    succeeds := false
  },
  {
    setup := "seq 100000 > file; cp file copy"
    commands := ["w"]
    filter := "cmp file copy"
    leavesIn := "nothing"
    leavesNothing := true
  },
  {
    setup := "printf '%0100000d\\n' 0 > file"
    commands := ["=", "$p"]
    prints := ["1", "0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"]
    leavesIn := "nothing"
    leavesNothing := true
  },
  { commands := ["r /dev/null", "="], prints := ["3"] },
  { commands := ["w /dev/null", "f"], prints := ["file"] },
  { setup := ": > other", commands := ["e other", "=", "f"], prints := ["0", "other"] },
  {
    commands := ["1w new", "e new", ",p"]
    prints := ["one"]
    leaves := ["one"]
    leavesIn := "new"
  }]

public def writeErrors : List Session := [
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
  }]

public def shell : List Session := [
  { commands := ["!echo hi"], prints := ["hi"] },
  { options := [], commands := ["!echo hi"], prints := ["14", "hi", "!"] },
  { commands := ["r !echo hi", "p", "Q"], prints := ["hi"] },
  { commands := ["1,2w !cat"], prints := ["one", "two"] },
  { commands := ["!echo hi", "!!"], prints := ["hi", "echo hi", "hi"] },
  { commands := ["!echo %"], prints := ["echo file", "file"] },
  { commands := ["!echo \\%"], prints := ["%"] },
  { commands := ["!!"], prints := ["?"], succeeds := false },
  { commands := ["!false", "p"], prints := ["three"] },
  { commands := ["!echo a; echo b"], prints := ["a", "b"] },
  { commands := ["!"] },
  { commands := ["!echo hi", "!! there"], prints := ["hi", "echo hi there", "hi there"] },
  { commands := ["!echo %", "!!"], prints := ["echo file", "file", "echo file", "file"] },
  { commands := ["!cat file"], prints := ["one", "two", "three"] },
  { operands := [], commands := ["!echo %"], prints := ["?"], succeeds := false },
  { commands := ["!echo x >&2"], diagnoses := true },
  { commands := ["1", "!true", "p"], prints := ["one", "one"] },
  { options := [], commands := ["!echo hi", "q"], filter := "tail -n +2", prints := ["hi", "!"] },
  { setup := "export SHELL=/usr/bin/false", commands := ["!echo hi"], prints := ["hi"] },
  { setup := "export SHELL=/usr/bin/false", commands := ["r !echo x", "$p", "Q"], prints := ["x"] }]

public def options : List Session := [
  { options := ["-x"], commands := ["q"], diagnoses := true, succeeds := false },
  { options := ["-p"], operands := [], commands := ["q"], diagnoses := true, succeeds := false },
  { options := ["-sp", "> "], commands := ["q"], prints := ["> "], endsAtPrompt := true },
  { options := ["-s", "-p> "], commands := ["q"], prints := ["> "], endsAtPrompt := true },
  { options := ["-ss"], commands := ["p"], prints := ["three"] }]

public def signals : List Session := [
  { commands := ["1", .signal "INT", "p"], filter := "grep .", prints := ["one", "?", "one"] },
  {
    commands := ["a", "x", .signal "INT", ",p", "Q"]
    filter := "grep ."
    prints := ["?", "one", "two", "three", "x"]
  },
  {
    commands := ["H", .signal "INT", "p"]
    filter := "grep ."
    prints := ["?", "Interrupt", "three"]
  },
  { commands := ["1", .signal "QUIT", "p"], prints := ["one", "one"] },
  { commands := ["1d", .signal "HUP", "1p"], leaves := ["two", "three"], leavesIn := "ed.hup" },
  { commands := ["1d", .signal "HUP"] },
  {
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
  },
  {
    commands := ["1d", .signal "INT", ",p", "Q"]
    filter := "grep ."
    prints := ["?", "two", "three"]
  }]

public def terminals : List Session := [
  { onTerminal := true, commands := ["p", "q"], prints := ["three"] },
  { onTerminal := true, commands := ["D", "1p", "q"], prints := ["?", "one"], succeeds := false },
  { onTerminal := true, commands := ["p", .unterminated "\x04"], prints := ["three"] },
  {
    onTerminal := true
    commands := ["1d", .unterminated "\x04", .unterminated "\x04"]
    prints := ["?"]
    succeeds := false
  },
  {
    options := ["-s", "-p", "> "]
    onTerminal := true
    commands := ["p", "q"]
    prints := ["> three", "> "]
    endsAtPrompt := true
  },
  {
    setup := "stty rows 10; seq 100 > file"
    onTerminal := true
    commands := ["1z", ".=", "q"]
    prints := ["1", "2", "3", "4", "5", "6", "7", "8", "8"]
    leavesIn := "nothing"
    leavesNothing := true
  },
  {
    onTerminal := true
    commands := ["!sleep 9; echo late", .unterminated "\x03", "p", "q"]
    filter := "grep -E 'late|three'"
    prints := ["three"]
  },
  {
    onTerminal := true
    commands := ["a", "x", .unterminated "\x03", "p", "Q"]
    filter := "grep ."
    prints := ["?", "x"]
  }]

public def searching : List Session := [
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
  { file := ["a/b", "c"], commands := ["/[/]/p"], prints := ["a/b"] },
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
  { file := ["a?b", "c"], commands := ["?a\\?b?p"], prints := ["a?b"] },
  { file := ["a/b", "c"], commands := ["?a/b?p"], prints := ["a/b"] },
  { file := ["a?b", "c"], commands := ["/a?b/p"], prints := ["a?b"] },
  { commands := ["/one/ka", "'a="], prints := ["1"] },
  { commands := ["/two/d", ",p", "Q"], prints := ["one", "three"] },
  { commands := ["1", "2,/three/p"], prints := ["one", "two", "three"] },
  { commands := ["/one"], prints := ["one"] },
  { commands := ["?two"], prints := ["two"] },
  { commands := ["/one/;/two"], prints := ["two"] },
  { commands := ["s/three/x/", "/two/", "//p", "Q"], prints := ["two", "two"] }]

public def substituting : List Session := [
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
  { file := ["ab"], commands := ["s/\\(x\\)*a/[\\1]/p", "Q"], prints := ["[]b"] },
  { file := ["ab"], commands := ["s/a/\\//p", "Q"], prints := ["/b"] },
  { file := ["ab"], commands := ["s,a,\\,,p", "Q"], prints := [",b"] },
  { file := ["ab"], commands := ["s/a/\\\\/p", "Q"], prints := ["\\b"] },
  { file := ["ab"], commands := ["s/a/x%/p", "Q"], prints := ["x%b"] },
  { file := ["ab"], commands := ["s/a/\\%/p", "Q"], prints := ["%b"] },
  { file := ["aaaa"], commands := ["s/a/x/3p", "Q"], prints := ["aaxa"] },
  { file := ["aaaa"], commands := ["s/a/x/9"], prints := ["?"], succeeds := false },
  { file := ["a/b"], commands := ["s/\\//x/p", "Q"], prints := ["axb"] },
  { file := ["a/b"], commands := ["s/[/]/x/p", "Q"], prints := ["axb"] },
  { commands := [",s/$/!/", ",p", "Q"], prints := ["one!", "two!", "three!"] },
  { commands := [",s/^/> /", ",p", "Q"], prints := ["> one", "> two", "> three"] },
  { file := ["ab", "b", "ac"], commands := [",s/a/x/", ",p", "Q"], prints := ["xb", "b", "xc"] },
  { file := ["a", "b", "c"], commands := ["1,2s/a/x/", ".=", "Q"], prints := ["1"] },
  { file := ["a"], commands := ["s/a/b\\", "c/p", "Q"], prints := ["c"] },
  { file := ["a"], commands := ["s/a/x\\", "y\\", "z/", ",p", "Q"], prints := ["x", "y", "z"] },
  { commands := ["1s/o/0/", "2s//0/p", "Q"], prints := ["tw0"] },
  { commands := ["1s/o//", "p", "Q"], prints := ["ne"] },
  { commands := ["1s/o", "Q"], prints := ["?"], succeeds := false },
  { commands := ["1s/one//", "1l", "Q"], prints := ["$"] },
  { file := ["aa"], commands := ["s/a/x/gn", "Q"], prints := ["1\txx"] },
  { file := ["aa"], commands := ["s/a/x/2l", "Q"], prints := ["ax$"] },
  { file := ["a"], commands := ["s|a|x|p", "Q"], prints := ["x"] },
  { file := ["a"], commands := ["sxaxbxp", "Q"], prints := ["b"] },
  { commands := ["1,2s/zzz/x/"], prints := ["?"], succeeds := false },
  {
    file := ["abcdefghi"]
    commands := ["s/\\(a\\)\\(b\\)\\(c\\)\\(d\\)\\(e\\)\\(f\\)\\(g\\)\\(h\\)\\(i\\)/\\9\\1/p", "Q"]
    prints := ["ia"]
  }]

public def globally : List Session := [
  { commands := ["g/o/p"], prints := ["one", "two"] },
  { commands := ["g/o/"], prints := ["one", "two"] },
  { commands := ["v/o/p"], prints := ["three"] },
  { commands := ["g/t/d", ",p", "Q"], prints := ["one"] },
  { commands := ["g/o"], prints := ["one", "two"] },
  { commands := ["g,o,p"], prints := ["one", "two"] },
  { commands := ["2,3g/t/p"], prints := ["two", "three"] },
  { commands := ["1,2v/one/p"], prints := ["two"] },
  { commands := ["g/o/m0", ",p", "Q"], prints := ["two", "one", "three"] },
  { commands := ["g/o/s/o/0/\\", "p", "Q"], prints := ["0ne", "tw0"] },
  { commands := ["g/t/a\\", "x", ",p", "Q"], prints := ["one", "two", "x", "three", "x"] },
  { commands := ["g/one/s//1/p", "Q"], prints := ["1"] },
  { commands := ["1", "g/zzz/p", ".="], prints := ["one", "1"] },
  { commands := ["g/o/p", ".="], prints := ["one", "two", "2"] },
  { file := ["a1", "a2", "a3", "a4"], commands := ["g/a/.+1d", ",p", "Q"], prints := ["a1", "a3"] },
  { commands := ["g/two/i\\", "x", ",p", "Q"], prints := ["one", "x", "two", "three"] },
  { commands := ["g/two/c\\", "x", ",p", "Q"], prints := ["one", "x", "three"] },
  {
    commands := ["g/o/a\\", "x\\", "y", ",p", "Q"]
    prints := ["one", "x", "y", "two", "x", "y", "three"]
  },
  { commands := ["g/two/a\\", "x\\", ".\\", "p", "Q"], prints := ["x"] },
  { commands := ["g/^/m0", ",p", "Q"], prints := ["three", "two", "one"] },
  { commands := ["g/./t.", ",p", "Q"], prints := ["one", "one", "two", "two", "three", "three"] },
  { commands := ["g/one/j", ",p", "Q"], prints := ["onetwo", "three"] },
  { commands := ["g/o/s//0/", ",p", "Q"], prints := ["0ne", "tw0", "three"] },
  { commands := ["g/zzz/d", ",p"], prints := ["one", "two", "three"] },
  { commands := ["v/zzz/p"], prints := ["one", "two", "three"] },
  { file := ["a", "", "b"], commands := ["v/./d", "=", "Q"], prints := ["2"] },
  { commands := ["g/o/n"], prints := ["1\tone", "2\ttwo"] },
  { commands := ["g/o/="], prints := ["3", "3"] },
  { commands := ["g/o/.="], prints := ["1", "2"] },
  { commands := ["g/o/l"], prints := ["one$", "two$"] },
  { commands := ["g/o/kx", "'x="], prints := ["2"] },
  { commands := ["g/one/+1p"], prints := ["two"] },
  { commands := ["g/one/.,+1p"], prints := ["one", "two"] },
  { commands := ["g/two/r !echo x", ",p", "Q"], prints := ["one", "two", "three", "x"] },
  { commands := ["g/two/.r !echo x", ",p", "Q"], prints := ["one", "two", "x", "three"] },
  { commands := ["g/o/w !cat"], prints := ["one", "two", "three", "one", "two", "three"] },
  { commands := ["g/o/v/t/p"], prints := ["?"], succeeds := false },
  { commands := ["g/o/G/t/"], prints := ["?"], succeeds := false },
  { commands := ["v/o/g/t/p"], prints := ["?"], succeeds := false },
  { commands := ["g/o/D", ".="], prints := ["?", "1"], succeeds := false },
  { commands := ["v/o"], prints := ["three"] },
  { commands := ["v,o,p"], prints := ["three"] },
  { commands := ["g/one/s/o/0/\\", "s/n/N/\\", "p", "Q"], prints := ["0Ne"] },
  { commands := ["g/o/", ".="], prints := ["one", "two", "2"] }]

public def interactively : List Session := [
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
  { commands := ["G/o/", "n", ""], prints := ["one", "1\tone", "two"] },
  { commands := ["G/o/", "g/x/p"], prints := ["one", "?"], succeeds := false },
  { commands := ["G/o/", "D"], prints := ["one", "?"], succeeds := false },
  { commands := ["G/o/", "+1d", ",p", "Q"], prints := ["one", "one", "three"] },
  { commands := ["G/zzz/"] },
  { commands := ["1,2V/one/", ""], prints := ["two"] },
  { commands := ["G,o,", "", ""], prints := ["one", "two"] },
  { commands := ["G/o", "", ""], prints := ["one", "two"] }]

public def expressions : List Session := [
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/ab*c/p"]
    prints := ["ac", "abc", "abbc", "abbbc"]
  },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/abb*c/p"]
    prints := ["abc", "abbc", "abbbc"]
  },
  { file := ["ac", "abc", "abbc", "abbbc", "xyz"], commands := ["g/a.c/p"], prints := ["abc"] },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/^a/p"]
    prints := ["ac", "abc", "abbc", "abbbc"]
  },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/c$/p"]
    prints := ["ac", "abc", "abbc", "abbbc"]
  },
  { file := ["ac", "abc", "abbc", "abbbc", "xyz"], commands := ["g/^abc$/p"], prints := ["abc"] },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/ab\\{2\\}c/p"]
    prints := ["abbc"]
  },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/ab\\{2,\\}c/p"]
    prints := ["abbc", "abbbc"]
  },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/ab\\{1,2\\}c/p"]
    prints := ["abc", "abbc"]
  },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/ab\\{0\\}c/p"]
    prints := ["ac"]
  },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/ab\\{0,1\\}c/p"]
    prints := ["ac", "abc"]
  },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/a.*c/p"]
    prints := ["ac", "abc", "abbc", "abbbc"]
  },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/^\\(ab\\)/p"]
    prints := ["abc", "abbc", "abbbc"]
  },
  {
    file := ["ac", "abc", "abbc", "abbbc", "xyz"]
    commands := ["g/x*/p"]
    prints := ["ac", "abc", "abbc", "abbbc", "xyz"]
  },
  { file := ["ac", "abc", "abbc", "abbbc", "xyz"], commands := ["g/^....$/p"], prints := ["abbc"] },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a\\.c/p"]
    prints := ["a.c"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a\\*c/p"]
    prints := ["a*c"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a^b/p"]
    prints := ["a^b"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a$b/p"]
    prints := ["a$b"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/\\[x\\]/p"]
    prints := ["[x]"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a\\\\b/p"]
    prints := ["a\\b"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a[.]c/p"]
    prints := ["a.c"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a[*]c/p"]
    prints := ["a*c"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a[\\]b/p"]
    prints := ["a\\b"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a[-]b/p"]
    prints := ["a-b"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a[$^]b/p"]
    prints := ["a^b", "a$b"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/[]]/p"]
    prints := ["[x]"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/[[]/p"]
    prints := ["[x]"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/a[^.*]c/p"]
    prints := ["abc"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/\\^/p"]
    prints := ["a^b"]
  },
  {
    file := ["a.c", "a*c", "abc", "a^b", "a$b", "[x]", "a-b", "a\\b"]
    commands := ["g/\\$/p"]
    prints := ["a$b"]
  },
  { file := ["*a", "a", "b*"], commands := ["g/^*a/p"], prints := ["*a"] },
  { file := ["*a", "a", "b*"], commands := ["g/*a/p"], prints := ["*a"] },
  { file := ["*a", "a", "b*"], commands := ["g/\\(*a\\)/p"], prints := ["*a"] },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/^[a-c]*$/p"]
    prints := ["abc"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/^[^a-z]*$/p"]
    prints := ["ABC", "123", "_"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/^[[:alpha:]]*$/p"]
    prints := ["abc", "ABC"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/[[:digit:]]/p"]
    prints := ["123", "a1"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/^[[:alnum:]]*$/p"]
    prints := ["abc", "ABC", "123", "a1"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/[[:space:]]/p"]
    prints := ["a b"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/[[:blank:]]/p"]
    prints := ["a b"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/[[:upper:]]/p"]
    prints := ["ABC"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/[[:lower:]]/p"]
    prints := ["abc", "a b", "a1"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/[[:punct:]]/p"]
    prints := ["_"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/^[[:xdigit:]]*$/p"]
    prints := ["abc", "ABC", "123", "a1"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/^[^[:alnum:]]$/p"]
    prints := ["_"]
  },
  {
    file := ["abc", "ABC", "123", "a b", "_", "a1"]
    commands := ["g/[[:digit:]_]/p"]
    prints := ["123", "_", "a1"]
  },
  { file := ["a\x01b", "ab"], commands := ["g/[[:cntrl:]]/p"], prints := ["a\x01b"] },
  { file := ["\x01", "a"], commands := ["g/[[:print:]]/p"], prints := ["a"] },
  { file := [" ", "a"], commands := ["g/[[:graph:]]/p"], prints := ["a"] },
  { file := ["a-b", "ab", "a]b"], commands := ["g/[[.-.]]/p"], prints := ["a-b"] },
  { file := ["a-b", "ab", "a]b"], commands := ["g/a[[=-=]]b/p"], prints := ["a-b"] },
  { file := ["a-b", "ab", "a]b"], commands := ["g/a[]-]b/p"], prints := ["a-b", "a]b"] },
  { file := ["a-b", "ab", "a]b"], commands := ["g/a[^]-]*b/p"], prints := ["ab"] },
  { file := ["abab", "abba", "aa"], commands := ["g/\\(ab\\)\\1/p"], prints := ["abab"] },
  { file := ["abab", "abba", "aa"], commands := ["g/\\(.\\)\\1/p"], prints := ["abba", "aa"] },
  {
    file := ["abab", "abba", "aa"]
    commands := ["g/^\\(.\\)\\(.\\)\\2\\1$/p"]
    prints := ["abba"]
  },
  { file := ["abab", "abba", "aa"], commands := ["g/^\\(ab\\)*$/p"], prints := ["abab"] },
  { file := ["abab", "abba", "aa"], commands := ["g/^\\(a\\(b\\)\\)\\2/p"], prints := ["abba"] },
  { file := ["abab", "abba", "aa"], commands := ["g/^\\(ab\\)\\{2\\}$/p"], prints := ["abab"] },
  { file := ["a", "", "b"], commands := ["g/^$/p"], prints := [""] },
  { file := ["a{2}", "aa"], commands := ["g/a{2}/p"], prints := ["a{2}"] },
  { file := ["a+b", "a?b", "a|b", "(a)"], commands := ["g/a+b/p"], prints := ["a+b"] },
  { file := ["a+b", "a?b", "a|b", "(a)"], commands := ["g/a|b/p"], prints := ["a|b"] },
  { file := ["a+b", "a?b", "a|b", "(a)"], commands := ["g/(a)/p"], prints := ["(a)"] },
  { file := ["a+b", "a?b", "a|b", "(a)"], commands := ["g/a?b/p"], prints := ["a?b"] },
  { file := ["a/b", "ab"], commands := ["g/a\\/b/p"], prints := ["a/b"] },
  { file := ["a/b", "ab"], commands := ["g/a[/]b/p"], prints := ["a/b"] },
  { file := ["ab", "aB"], commands := ["g/aB/p"], prints := ["aB"] }]

public def invalidExpressions : List Session := [
  { commands := ["/[a/p"], prints := ["?"], succeeds := false },
  { commands := ["/\\(a/p"], prints := ["?"], succeeds := false },
  { commands := ["/a\\)/p"], prints := ["?"], succeeds := false },
  { commands := ["/a\\{1/p"], prints := ["?"], succeeds := false },
  { commands := ["/a\\{2,1\\}/p"], prints := ["?"], succeeds := false },
  { commands := ["/[b-a]/p"], prints := ["?"], succeeds := false },
  { commands := ["/[[:nope:]]/p"], prints := ["?"], succeeds := false },
  { commands := ["/\\(a\\)\\2/p"], prints := ["?"], succeeds := false },
  { commands := ["/a\\/p"], prints := ["?"], succeeds := false }]

public def regexErrorMessages : List Session := [
  { commands := ["H", "/zzz/p"], prints := ["?", "No match"], succeeds := false },
  { commands := ["H", "s/zzz/x/"], prints := ["?", "No match"], succeeds := false },
  { commands := ["H", "//p"], prints := ["?", "No previous pattern"], succeeds := false },
  { commands := ["H", "/[/p"], prints := ["?", "Unbalanced brackets ([])"], succeeds := false },
  { commands := ["H", "s/"], prints := ["?", "Missing pattern delimiter"], succeeds := false },
  { commands := ["H", "g"], prints := ["?", "Invalid pattern delimiter"], succeeds := false },
  { commands := ["H", "1s/o/%/"], prints := ["?", "No previous substitution"], succeeds := false },
  {
    commands := ["H", "g/o/g/o/p"]
    prints := ["?", "Cannot nest global commands"]
    succeeds := false
  }]

public def strictly : List Session := [
  {
    onTerminal := true
    commands := ["D\n1p", "2p", "q"]
    prints := ["?", "two"]
    succeeds := false
  },
  { onTerminal := true, commands := [.unterminated "\x03", "p", "q"], prints := ["?", "three"] },
  { commands := ["1", .signal "INT", "p"], prints := ["one", "?", "one"] },
  { options := ["-s", "-p", ""], commands := ["p"], prints := ["three"] },
  {
    setup := "chmod 000 file"
    commands := ["=", "Q"]
    prints := ["0"]
    leavesIn := "nothing"
    leavesNothing := true
    diagnoses := true
    succeeds := false
  },
  { commands := ["s/e*/X/gp", "Q"], prints := ["XtXhXrX"] },
  { file := ["abc"], commands := ["s/x*/-/gp", "Q"], prints := ["-a-b-c-"] }]

end Sessions
