-- Written by Claude.

module

import Tests.Integration.Suites
import Tests.Roadmap
import Tests.Runner

public def main (args : List String) : IO UInt32 := do
  let selection ← IO.ofExcept (Selection.parse args)
  let ed ← IO.FS.realPath (selection.ed.getD ".lake/build/bin/ed")
  runSelected selection (sessionSuites ed)
