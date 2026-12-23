-- Written by Claude.

module

public import Tests.Infra.TestSuite
import all Tests.Infra.TestSuite

public import Tests.Ansi

open TestSuite in
@[nospecialize]
public def runSuite [BEq β] (label : String) (suite : TestSuite α β) : IO Summary := do
  let outcomes := checkSuite suite
  let passed := outcomes.countP (·.pass)
  let color := if passed == outcomes.length then Ansi.green else Ansi.red
  IO.println s!"{color s!"{passed}/{outcomes.length}"} {label}"
  present outcomes

open TestSuite in
public def runUntilFailure (suites : List (IO Summary)) : IO UInt32 := do
  match suites with
  | [] => return 0
  | suite :: rest =>
    if (← suite).ok then return ← runUntilFailure rest
    unless rest.isEmpty do IO.println (Ansi.dim s!"{rest.length} suites not run")
    return 1
