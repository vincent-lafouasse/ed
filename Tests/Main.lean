module

import Tests.Address

def tests : List (String × Bool) :=
  Tests.Address.tests

public def main : IO UInt32 := do
  let failures := tests.filter (fun (_, ok) => !ok)
  for (name, _) in failures do
    IO.eprintln s!"FAIL: {name}"
  IO.println s!"{tests.length - failures.length}/{tests.length} passed"
  pure (if failures.isEmpty then 0 else 1)
