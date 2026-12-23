module

import all Tests.Infra.TestSuite
import Tests.Infra.Instances

import all Tests.Instances
import all Tests.Address
import all Tests.Command

open TestSuite in
def runSuite [BEq β] (label : String) (suite : TestSuite α β) : IO UInt32 := do
  let summary ← present (checkSuite suite)
  let () ← IO.println s!"{label}: {summary.passed}/{summary.total}"
  pure <| if summary.ok then 0 else 1

public def main : IO UInt32 := do
  let codes ←
    [runSuite "Address.parse" Tests.addressParse, runSuite "Address.Chain.parse" Tests.chainParse,
            runSuite "Command.Raw.parse" Tests.rawParse,
            runSuite "Command.Raw.resolve" Tests.rawResolve,
            runSuite "Command accepts" Tests.accepts].mapM
        id
  pure <| if codes.all (· == 0) then 0 else 1
