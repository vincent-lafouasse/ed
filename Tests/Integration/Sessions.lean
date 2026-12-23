module

public import Tests.Integration.Session

namespace Sessions

public def startAndQuit : List Session := [
  { commands := [] },
  { commands := ["q"] },
  { commands := ["Q"] },
  { options := [], commands := ["q"], prints := ["14"] },
  { file := [], options := [], commands := ["q"], prints := ["0"] },
  { options := ["-s", "-p", "> "], commands := ["q"], prints := ["> "] }]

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
  { file := ["a\tb\\c"], commands := ["l"], prints := ["a\\tb\\\\c$"] }]

public def scrolling : List Session := [
  { commands := ["1z"], prints := ["one", "two", "three"] },
  { commands := ["1", "z"], prints := ["one", "two", "three"] },
  { commands := ["1z2"], prints := ["one", "two"] },
  { commands := ["1z2", ".="], prints := ["one", "two", "2"] },
  { commands := ["1z2", "z"], prints := ["one", "two", "three"] },
  { commands := ["2z9"], prints := ["two", "three"] },
  { commands := ["1z2n"], prints := ["1\tone", "2\ttwo"] },
  { commands := ["z"], prints := ["?"], succeeds := false }]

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
  { file := [], commands := ["p"], prints := ["?"], succeeds := false }]

public def deleting : List Session := [
  { commands := ["2d", ",p", "Q"], prints := ["one", "three"] },
  { commands := ["1,2d", ",p", "Q"], prints := ["three"] },
  { commands := ["1d", ".=", "Q"], prints := ["1"] },
  { commands := ["$d", ".=", "Q"], prints := ["2"] },
  { commands := [",d", "=", "Q"], prints := ["0"] },
  { commands := ["1dp", "Q"], prints := ["two"] }]

public def inserting : List Session := [
  { commands := ["a", "four", ".", ",p", "Q"], prints := ["one", "two", "three", "four"] },
  { commands := ["0a", "zero", ".", ",p", "Q"], prints := ["zero", "one", "two", "three"] },
  { commands := ["2i", "x", "y", ".", ",p", "Q"], prints := ["one", "x", "y", "two", "three"] },
  { commands := ["2c", "x", ".", ",p", "Q"], prints := ["one", "x", "three"] },
  { commands := ["1,2c", "x", "y", "z", ".", ",p", "Q"], prints := ["x", "y", "z", "three"] },
  { commands := ["1a", "x", "y", ".", ".=", "Q"], prints := ["3"] },
  { commands := ["1a", ".", ".="], prints := ["1"] },
  { file := [], commands := ["a", "x", ".", ",p", "Q"], prints := ["x"] }]

public def rearranging : List Session := [
  { commands := ["1,2j", ",p", "Q"], prints := ["onetwo", "three"] },
  { commands := ["1,2j", ".=", "Q"], prints := ["1"] },
  { commands := ["1m$", ",p", "Q"], prints := ["two", "three", "one"] },
  { commands := ["3m0", ",p", "Q"], prints := ["three", "one", "two"] },
  { commands := ["1,2m3", ".=", "Q"], prints := ["3"] },
  { commands := ["1t.", ",p", "Q"], prints := ["one", "two", "three", "one"] },
  { commands := ["2,3t0", ",p", "Q"], prints := ["two", "three", "one", "two", "three"] },
  { commands := ["1t1", ".=", "Q"], prints := ["2"] }]

public def marking : List Session := [
  { commands := ["2ka", "'ap"], prints := ["two"] },
  { commands := ["1ka", "3kb", "'a,'bp"], prints := ["one", "two", "three"] },
  { commands := ["3ka", "1d", "'a=", "Q"], prints := ["2"] },
  { commands := ["1ka", "1m$", "'a=", "Q"], prints := ["3"] }]

public def undoing : List Session := [
  { commands := ["2d", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["1,2j", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["a", "x", ".", "u", ",p", "Q"], prints := ["one", "two", "three"] },
  { commands := ["1", "2d", "u", ".=", "Q"], prints := ["one", "1"] }]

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
  { commands := ["w other", "e other", "f"], prints := ["other"] }]

public def shell : List Session := [
  { commands := ["!echo hi"], prints := ["hi"] },
  { options := [], commands := ["!echo hi"], prints := ["14", "hi", "!"] },
  { commands := ["r !echo hi", "p", "Q"], prints := ["hi"] },
  { commands := ["1,2w !cat"], prints := ["one", "two"] }]

public def searching : List Session := [
  { commands := ["/two/p"], prints := ["two"] },
  { commands := ["?one?p"], prints := ["one"] },
  { commands := ["1", "/o/p"], prints := ["one", "two"] },
  { commands := ["/one/,/two/p"], prints := ["one", "two"] },
  { commands := ["/two"], prints := ["two"] }]

public def substituting : List Session := [
  { commands := ["1s/o/0/p", "Q"], prints := ["0ne"] },
  { commands := [",s/e/E/g", ",p", "Q"], prints := ["onE", "two", "thrEE"] },
  { commands := ["2s/w/[&]/p", "Q"], prints := ["t[w]o"] }]

public def globally : List Session := [
  { commands := ["g/o/p"], prints := ["one", "two"] },
  { commands := ["g/o/"], prints := ["one", "two"] },
  { commands := ["v/o/p"], prints := ["three"] },
  { commands := ["g/t/d", ",p", "Q"], prints := ["one"] }]

end Sessions
