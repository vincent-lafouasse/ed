module

public import Tests.Infra.TestSuite

import Tests.Ansi
import Tests.Runner

public structure Session where
  file : List String := ["one", "two", "three"]
  options : List String := ["-s"]
  commands : List String
  prints : List String := []
  leaves : List String := file
  succeeds : Bool := true

namespace Session

structure Observation where
  prints : List String
  leaves : List String
  succeeds : Bool
  deriving BEq

def toText (lines : List String) : String :=
  String.join (lines.map (· ++ "\n"))

def toLines (text : String) : List String :=
  if text.isEmpty then [] else (text.dropSuffix "\n").toString.splitOn "\n"

def expected (session : Session) : Observation :=
  { prints := session.prints, leaves := session.leaves, succeeds := session.succeeds }

def observe (ed : System.FilePath) (session : Session) : IO Observation :=
  IO.FS.withTempDir λ dir => do
    let file := dir / "file"
    IO.FS.writeFile file (toText session.file)
    let args := (session.options ++ ["file"]).toArray
    let { stdout, exitCode, .. } ←
      IO.Process.output { cmd := ed.toString, args, cwd := dir } (toText session.commands)
    let leaves := toLines (← IO.FS.readFile file)
    pure { prints := toLines stdout, leaves, succeeds := exitCode == 0 }

def describeLines (lines : List String) : String :=
  if lines.isEmpty then "nothing" else ", ".intercalate (lines.map λ line => s!"`{line}`")

def describeExit (succeeds : Bool) : String :=
  if succeeds then "success" else "failure"

def difference (label expected actual : String) : List String :=
  if expected == actual then [] else [
    s!"    {Ansi.dim s!"{label}, expected"}  {Ansi.green expected}",
    s!"    {Ansi.dim s!"{label}, actual"}    {Ansi.red actual}"]

def report (name : String) (expected actual : Observation) : String :=
  "\n".intercalate <|
    s!"  {Ansi.bold name}"
      :: difference "output" (describeLines expected.prints) (describeLines actual.prints)
      ++ difference "file" (describeLines expected.leaves) (describeLines actual.leaves)
      ++ difference "exit" (describeExit expected.succeeds) (describeExit actual.succeeds)

open TestSuite in
public def runAll (ed : System.FilePath) (label : String) (sessions : List Session) :
    IO Summary := do
  let cases ← sessions.mapM λ session => do
    let name := s!"{" ".intercalate ("ed" :: session.options)}: {describeLines session.commands}"
    pure { name, input := ← session.observe ed, expected := session.expected }
  runSuite label {
    checker := { run := id, report := λ case actual => report case.name case.expected actual }
    cases
  }

end Session
