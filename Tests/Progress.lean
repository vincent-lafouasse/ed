-- Written by Claude.

module

public import Tests.Infra.TestSuite
import all Tests.Infra.TestSuite

public import Tests.Roadmap
public import Tests.Runner
import all Tests.Roadmap

import Tests.Ansi

open TestSuite

inductive Stage
  | step (step : Step)
  | compliance
  | beyondGnu
  deriving BEq

namespace Stage

def all : List Stage :=
  Step.all.map step ++ [compliance, beyondGnu]

def name (stage : Stage) : String :=
  match stage with
  | step s => s.name
  | compliance => "compliance"
  | beyondGnu => "beyond GNU"

def goal (stage : Stage) : String :=
  match stage with
  | step s => s.goal
  | compliance => "corner cases of every step"
  | beyondGnu => "where GNU ed departs from the standard"

def depth (stage : Stage) : Nat :=
  match stage with
  | step s => s.path.length - 1
  | _ => 0

def above (stage : Stage) : List Stage :=
  match stage with
  | step s => s.path.filter (· != s) |>.map step
  | compliance => Step.all.map step
  | beyondGnu => Step.all.map step ++ [compliance]

def holds (stage : Stage) (group : Group α) : Bool :=
  match stage with
  | step s => group.priority == .basic && group.lastStep == s.position
  | compliance => group.priority == .compliance
  | beyondGnu => group.priority == .beyondGnu

end Stage

def padded (width : Nat) (text : String) : String :=
  text.pushn ' ' (width - text.length)

structure Progress where
  stage : Stage
  summary : Summary := {}
  waiting : Nat := 0
  reachable : Bool
  firstFailure : Option String := .none

namespace Progress

def done (progress : Progress) : Bool :=
  progress.reachable && progress.summary.ok

def add (progress : Progress) (suite : Run) : IO Progress := do
  let (output, summary) ← IO.FS.withIsolatedStreams do (← suite everything).print
  return { progress with
    summary := {
      passed := progress.summary.passed + summary.passed
      total := progress.summary.total + summary.total
    }
    firstFailure := progress.firstFailure <|> if summary.ok then .none else .some output
  }

def measure (tables sessions : List (Group Run)) (finished : List Stage) (stage : Stage) :
    IO Progress := do
  let reachable := stage.above.all finished.contains
  let ready (group : Group Run) : Bool :=
    reachable && group.needs.all λ need => .step need == stage || finished.contains (.step need)
  let (runnable, waiting) := sessions.filter stage.holds |>.partition ready
  let suites := tables.filter stage.holds ++ runnable
  suites.foldlM (λ progress group => progress.add group.content)
    { stage, reachable, waiting := waiting.length }

def describe (current : Option Stage) (progress : Progress) : String :=
  let { stage, summary, waiting, .. } := progress
  let isCurrent := current == .some stage
  let marker := if progress.done then Ansi.green "✓" else if isCurrent then Ansi.red "→" else "·"
  let name := "".pushn ' ' (2 * stage.depth) ++ stage.name
  let count := s!"{summary.passed}/{summary.total}"
  let count := if summary.total == 0 then "" else count
  let color := if summary.ok then Ansi.dim else Ansi.red
  let waiting := if waiting == 0 then "" else s!", {waiting} suites waiting"
  let name := padded 24 name
  let name := if isCurrent then Ansi.bold name else name
  s!"{marker} {name}{color (padded 9 count)} {stage.goal}{Ansi.dim waiting}"

end Progress

public def followRoadmap (tables sessions : List (Group Run)) : IO UInt32 := do
  let mut roadmap : List Progress := []
  for stage in Stage.all do
    let finished := roadmap.filter Progress.done |>.map Progress.stage
    roadmap := roadmap ++ [← Progress.measure tables sessions finished stage]
  let current := roadmap.find? (!·.done)
  if let .some failure := current >>= Progress.firstFailure then IO.println failure
  for progress in roadmap do
    IO.println (progress.describe (current.map Progress.stage))
  return if current.isNone then 0 else 1
