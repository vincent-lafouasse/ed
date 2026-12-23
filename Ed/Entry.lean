module

import Ed.Config
import Ed.Repl
import Ed.State

public def entry (args : List String) : IO UInt32 := do
  let cfg ← Config.parse args |> IO.ofExcept
  let state ← State.fromConfig cfg
  Repl.run state
