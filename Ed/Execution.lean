module

public import Ed.Command
public import Ed.State

public def Command.execute (state : State) (command : Command) : IO State := do
  IO.println s!"!!! FIXME: `{repr command}` IS NOT IMPLEMENTED !!!"
  return state
