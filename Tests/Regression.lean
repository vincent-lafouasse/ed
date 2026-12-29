-- Written by Claude.

module

public import Tests.Runner

import Std.Data.HashSet

namespace Regression

def cache : System.FilePath := ".lake/passing-tests"

public def started : IO Bool :=
  cache.pathExists

public def start (suites : List Run) : IO UInt32 := do
  if ← started then
    IO.println "already started, `lake test -- done` first"
    return 1
  let reports ← suites.mapM (· everything)
  let outcomes := reports.flatMap Report.outcomes
  let passing := outcomes.filter (·.snd.pass) |>.map λ (key, _) => key.quote
  IO.FS.writeFile cache ("\n".intercalate passing)
  IO.println s!"{passing.length} of {outcomes.length} tests pass"
  IO.println (Ansi.dim "`lake test` now only checks those, until `lake test -- done`")
  return 0

public def check (suites : List Run) : IO UInt32 := do
  let passing := Std.HashSet.ofList (← IO.FS.lines cache).toList
  let reports ← suites.mapM (· λ key => passing.contains key.quote)
  let outcomes := reports.flatMap Report.outcomes
  for report in reports do
    let broken := report.outcomes.filter (!·.snd.pass)
    unless broken.isEmpty do discard { report with outcomes := broken }.print
  let broken := outcomes.countP (!·.snd.pass)
  let missing := passing.size - outcomes.length
  let color := if broken == 0 then Ansi.green else Ansi.red
  IO.println (color s!"regressions: {broken} of {outcomes.length} tests")
  unless missing == 0 do
    IO.println (Ansi.red s!"renamed or removed since the start: {missing}")
  IO.println (Ansi.dim "`lake test -- done` to go back to the roadmap")
  return if broken + missing == 0 then 0 else 1

public def finish : IO UInt32 := do
  unless ← started do
    IO.println "not started, `lake test -- start` first"
    return 1
  IO.FS.removeFile cache
  return 0

end Regression
