module

import all Tests.Infra.TestSuite
import Tests.Infra.Instances

import all Tests.Instances
import all Tests.Address
import all Tests.Command
import all Tests.Config

open TestSuite in
def runSuite [BEq β] (label : String) (suite : TestSuite α β) : IO Summary := do
  let outcomes := checkSuite suite
  IO.println s!"{label}: {outcomes.countP (·.pass)}/{outcomes.length}"
  present outcomes

public def main : IO UInt32 := do
  let summaries ← [
    runSuite "Address.parse, symbols and marks" Tests.symbolsAndMarks,
    runSuite "Address.parse, line numbers" Tests.lineNumbers,
    runSuite "Address.parse, offsets" Tests.offsets,
    runSuite "Address.parse, searches" Tests.searches,
    runSuite "Address.parse, delimiters inside searches" Tests.delimitersInsideSearches,
    runSuite "Address.parse, unclosed searches" Tests.unclosedSearches,
    runSuite "Address.Chain.parse, separators" Tests.separators,
    runSuite "Address.Chain.parse, pairs" Tests.addressPairs,
    runSuite "Address.Chain.parse, more than two addresses" Tests.moreThanTwoAddresses,
    runSuite "Command.Raw.parse, command letters" Tests.commandLetters,
    runSuite "Command.Raw.parse, print suffixes" Tests.printSuffixes,
    runSuite "Command.Raw.parse, malformed commands" Tests.malformedCommands,
    runSuite "Command.Raw.resolve, address counts" Tests.addressCounts,
    runSuite "Config.parse, options" Tests.options,
    runSuite "Config.parse, files" Tests.files].mapM id
  let passed := (summaries.map (·.passed)).sum
  let total := (summaries.map (·.total)).sum
  IO.println s!"\n{passed}/{total} passed"
  pure <| if passed == total then 0 else 1
