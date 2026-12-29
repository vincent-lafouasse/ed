-- Written by Claude.

module

public import Tests.Infra.TestSuite
import all Tests.Infra.TestSuite

public import Tests.Ansi
public import Tests.Roadmap

open TestSuite

public structure Report where
  label : String
  outcomes : List (String × Outcome)

namespace Report

public def print (report : Report) : IO Summary := do
  let outcomes := report.outcomes.map Prod.snd
  let passed := outcomes.countP (·.pass)
  let color := if passed == outcomes.length then Ansi.green else Ansi.red
  IO.println s!"{color s!"{passed}/{outcomes.length}"} {report.label}"
  present outcomes

end Report

public abbrev Run := (keep : String → Bool) → IO Report

public def everything : String → Bool :=
  λ _ => true

-- numbers the cases that share a name, so that every case has its own key
def withKeys (label : String) (cases : List (Case α β)) : List (String × Case α β) :=
  cases.zipIdx.map λ (case, i) =>
    let namesakes := cases.take i |>.countP (·.name == case.name)
    (s!"{label} {case.name} {namesakes}", case)

public def select (label : String) (keep : String → Bool) (cases : List (Case α β)) :
    List (String × Case α β) :=
  withKeys label cases |>.filter λ (key, _) => keep key

@[nospecialize]
public def runCases [BEq β] (label : String) (checker : Checker α β)
    (cases : List (String × Case α β)) : Report :=
  { label, outcomes := cases.map λ (key, case) => (key, check checker case) }

@[nospecialize]
public def runSuite [BEq β] (label : String) (suite : TestSuite α β) : Run :=
  λ keep => return runCases label suite.checker (select label keep suite.cases)

@[nospecialize]
public def runGroups [BEq β] (label : String) (groups : List (Group (TestSuite α β))) :
    List (Group Run) :=
  groups.map λ group => runSuite s!"{label} {Ansi.dim s!"({group.describe})"}" <$> group

public def runUntilFailure (suites : List Run) : IO UInt32 := do
  match suites with
  | [] => return 0
  | suite :: rest =>
    let report ← suite everything
    if (← report.print).ok then return ← runUntilFailure rest
    unless rest.isEmpty do IO.println (Ansi.dim s!"{rest.length} suites not run")
    return 1

public def runSelected (selection : Selection) (groups : List (List (Group Run))) : IO UInt32 :=
  runUntilFailure (selection.order groups.flatten)
