module

import Ed.Entry

public def main (args : List String) : IO UInt32 := do
  match (← entry args |> EIO.toBaseIO) with
  | .ok status => pure status
  | .error err =>
    IO.eprintln err
    pure 1
