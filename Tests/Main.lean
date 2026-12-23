module

import all Tests.Infra.TestSuite

import Tests.Address

open TestSuite in
def runSuite [BEq β] (label : String) (suite : TestSuite α β) : IO UInt32 := do
  let summary ← present (checkSuite suite)
  let () ← IO.println s!"{label}: {summary.passed}/{summary.total}"
  pure <| if summary.ok then 0 else 1

def tests : List (String × Bool) :=
  Tests.Address.tests

public def main : IO UInt32 := do
  let failures := tests.filter (fun (_, ok) => !ok)
  for (name, _) in failures do
    IO.eprintln s!"FAIL: {name}"
  IO.println s!"{tests.length - failures.length}/{tests.length} passed"
  pure (if failures.isEmpty then 0 else 1)
