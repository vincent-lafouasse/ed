module

public import Tests.Integration.Session

namespace Sessions

public def startAndQuit : List Session := [
  { commands := [] },
  { commands := ["q"] },
  { commands := ["Q"] },
  { options := [], commands := ["q"], prints := ["14"] },
  { file := [], options := [], commands := ["q"], prints := ["0"] },
  { options := ["-s", "-p", "> "], commands := ["q"], prints := ["> "] },
  { operands := [], commands := ["="], prints := ["0"] },
  { options := ["-s", "--"], commands := [",p"], prints := ["one", "two", "three"] }]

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
  { file := ["\x07\x08\x0c\r\x0b"], commands := ["l"], prints := ["\\a\\b\\f\\r\\v$"] }]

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
  { commands := ["H", "H", "D"], prints := ["?"], succeeds := false }]

public def prompting : List Session := [
  { commands := ["P"], prints := ["*"] },
  { commands := ["P", "P"], prints := ["*"] },
  { commands := ["P", "p", "q"], prints := ["*three", "*"] },
  { options := ["-s", "-p", "> "], commands := ["P", "p"], prints := ["> three"] }]

public def lineNumbers : List Session := [
  { commands := ["="], prints := ["3"] },
  { commands := ["1", "="], prints := ["one", "3"] },
  { commands := ["1", ".="], prints := ["one", "1"] },
  { commands := ["1,2p", ".="], prints := ["one", "two", "2"] },
  { file := [], commands := ["="], prints := ["0"] }]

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
  { commands := ["1", "9p", ".="], prints := ["one", "?", "1"], succeeds := false }]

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
  { commands := ["H", "e nofile"], prints := ["?", "Cannot open input file"], succeeds := false },
  { commands := ["H", "r nofile"], prints := ["?", "Cannot open input file"], succeeds := false },
  { commands := ["H", "w nodir/x"], prints := ["?", "Cannot open output file"], succeeds := false },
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
  { commands := ["2dn", "Q"], prints := ["2\tthree"] }]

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
  { commands := ["1ap", "x", ".", "Q"], prints := ["x"] }]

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
  { commands := ["1t0p", "Q"], prints := ["one"] }]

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
  { commands := ["2ka", "1t0", "'a=", "Q"], prints := ["3"] }]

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
  { commands := ["u"], prints := ["?"], succeeds := false }]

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
  { commands := ["1s/o/o/", "Q"] }]

public def unfinishedInput : List Session := [
  { commands := ["a", "x"], prints := ["?"], succeeds := false },
  { commands := ["1c", "x"], prints := ["?"], succeeds := false }]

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
  { commands := ["r nofile"], prints := ["?"], succeeds := false },
  { commands := ["e nofile"], prints := ["?"], succeeds := false },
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
  { commands := ["e !echo hi", "p"], prints := ["hi"] }]

public def shell : List Session := [
  { commands := ["!echo hi"], prints := ["hi"] },
  { options := [], commands := ["!echo hi"], prints := ["14", "hi", "!"] },
  { commands := ["r !echo hi", "p", "Q"], prints := ["hi"] },
  { commands := ["1,2w !cat"], prints := ["one", "two"] },
  { commands := ["!echo hi", "!!"], prints := ["hi", "echo hi", "hi"] },
  { commands := ["!echo %"], prints := ["echo file", "file"] },
  { commands := ["!echo \\%"], prints := ["%"] },
  { commands := ["!!"], prints := ["?"], succeeds := false }]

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
  { commands := ["//p"], prints := ["?"], succeeds := false }]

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
  { commands := ["1s/o/%/"], prints := ["?"], succeeds := false }]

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
  { commands := ["g/o/p", ".="], prints := ["one", "two", "2"] }]

public def interactively : List Session := [
  { commands := ["G/o/", "", ""], prints := ["one", "two"] },
  { commands := ["G/o/", "p", "p"], prints := ["one", "one", "two", "two"] },
  {
    commands := ["G/o/", "s/o/0/", "&", ",p", "Q"]
    prints := ["one", "two", "0ne", "tw0", "three"]
  },
  { commands := ["V/o/", ""], prints := ["three"] },
  { commands := ["2,3G/t/", "", "1p"], prints := ["two", "three", "one"] },
  { commands := ["1", "G/zzz/", ".="], prints := ["one", "1"] }]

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

end Sessions
