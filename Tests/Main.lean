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
  let codes ← [
    runSuite "Address.parse" Tests.addressParse,
    runSuite "Address.Chain.parse" Tests.chainParse,
    runSuite "Command.Raw.parse" Tests.rawParse,
    runSuite "Command.Raw.resolve" Tests.rawResolve,
    runSuite "accepts line numbers" Tests.acceptsLineNumbers,
    runSuite "accepts offsets" Tests.acceptsOffsets,
    runSuite "accepts searches" Tests.acceptsSearches,
    runSuite "accepts delimiters inside searches" Tests.acceptsDelimitersInsideSearches,
    runSuite "accepts unclosed search at end of line" Tests.acceptsUnclosedSearchAtEndOfLine,
    runSuite "accepts more than two addresses" Tests.acceptsMoreThanTwoAddresses,
    runSuite "accepts print suffixes" Tests.acceptsPrintSuffixes,
    runSuite "rejects suffixed quit" Tests.rejectsSuffixedQuit,
    runSuite "rejects addressed quit" Tests.rejectsAddressedQuit,
    runSuite "rejects malformed commands" Tests.rejectsMalformedCommands].mapM id
  pure <| if codes.all (· == 0) then 0 else 1
