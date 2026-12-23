module

import all Tests.Infra.TestSuite
import Tests.Infra.Instances

import Tests.Ansi
import all Tests.Instances
import all Tests.Address
import all Tests.Command
import all Tests.Config

open TestSuite in
def runSuite [BEq β] (label : String) (suite : TestSuite α β) : IO Summary := do
  let outcomes := checkSuite suite
  let passed := outcomes.countP (·.pass)
  let color := if passed == outcomes.length then Ansi.green else Ansi.red
  IO.println s!"{color s!"{passed}/{outcomes.length}"} {label}"
  present outcomes

open TestSuite in
def runUntilFailure (suites : List (IO Summary)) : IO UInt32 := do
  match suites with
  | [] => return 0
  | suite :: rest =>
    if (← suite).ok then return ← runUntilFailure rest
    unless rest.isEmpty do IO.println (Ansi.dim s!"{rest.length} suites not run")
    return 1

public def main : IO UInt32 :=
  runUntilFailure [
    runSuite "Config.parse, options" Tests.options,
    runSuite "Config.parse, files" Tests.files,
    runSuite "Address.parse, symbols and marks" Tests.symbolsAndMarks,
    runSuite "Address.Chain.parse, separators" Tests.separators,
    runSuite "Command.Kind.parse, every command" Tests.commandKinds,
    runSuite "Command.Kind.parse, unknown letters" Tests.unknownLetters,
    runSuite "Command.Raw.parse, command letters" Tests.commandLetters,
    runSuite "Command.Raw.parse, malformed commands" Tests.malformedCommands,
    runSuite "Command.Raw.resolve, quit" Tests.quitAddresses,
    runSuite "Address.parse, line numbers" Tests.lineNumbers,
    runSuite "Address.parse, offsets" Tests.offsets,
    runSuite "Address.Chain.parse, pairs" Tests.addressPairs,
    runSuite "Address.Chain.parse, more than two addresses" Tests.moreThanTwoAddresses,
    runSuite "Address.parse, blanks" Tests.blanksInAddresses,
    runSuite "Address.Chain.parse, blanks" Tests.blanksAroundSeparators,
    runSuite "Command.Raw.parse, blanks" Tests.blanksBeforeCommandLetters,
    runSuite "Command.Raw.parse, print suffixes" Tests.printSuffixes,
    runSuite "Command.Raw.parse, suffixed commands" Tests.suffixedCommands,
    runSuite "Command.Raw.parse, refused suffixes" Tests.refusedSuffixes,
    runSuite "Command.Raw.resolve, single addresses" Tests.singleAddresses,
    runSuite "Command.Raw.resolve, defaults" Tests.commandDefaults,
    runSuite "Command.Raw.resolve, ranges" Tests.ranges,
    runSuite "Command.Raw.resolve, omitted sides" Tests.omittedRangeSides,
    runSuite "Command.Raw.resolve, semicolons" Tests.semicolonMovesCurrentLine,
    runSuite "Command.Raw.resolve, invalid lines" Tests.invalidLines,
    runSuite "Command.Raw.resolve, null past the last line" Tests.nullPastLastLine,
    runSuite "Command.Raw.resolve, empty buffer" Tests.linesOfEmptyBuffer,
    runSuite "Command.Raw.resolve, discarded addresses" Tests.discardedAddresses,
    runSuite "Command.Raw.resolve, commands without addresses" Tests.commandsWithoutAddresses,
    runSuite "Command.Raw.resolve, default addresses" Tests.defaultAddresses,
    runSuite "Command.Raw.resolve, given addresses" Tests.givenAddresses,
    runSuite "Command.Raw.resolve, extra addresses" Tests.extraAddresses,
    runSuite "Command.Raw.resolve, commands on an empty buffer" Tests.commandsOnEmptyBuffer,
    runSuite "Command.Raw.resolve, addressless commands" Tests.addresslessCommands,
    runSuite "Command.Raw.resolve, invalid lines for a, i, =, r" Tests.invalidSingleLines,
    runSuite "Command.Raw.resolve, invalid ranges for c, d, j, l, n, w" Tests.invalidRanges,
    runSuite "Command.Raw.resolve, current line of an empty buffer" Tests.currentLineOfEmptyBuffer,
    runSuite "Command.Raw.parse, arguments" Tests.commandArguments,
    runSuite "Command.Raw.resolve, invalid lines before an argument" Tests.linesBeforeArguments,
    runSuite "Command.Raw.resolve, invalid destinations" Tests.invalidDestinations,
    runSuite "Command.Raw.resolve, file arguments" Tests.fileArguments,
    runSuite "Command.Raw.resolve, marks" Tests.markArguments,
    runSuite "Command.Raw.resolve, destinations" Tests.destinations,
    runSuite "Command.Raw.resolve, regex arguments" Tests.regexArguments,
    runSuite "Address.parse, searches" Tests.searches,
    runSuite "Address.parse, delimiters inside searches" Tests.delimitersInsideSearches,
    runSuite "Address.parse, unclosed searches" Tests.unclosedSearches,
    runSuite "Address.parse, search offsets" Tests.searchOffsets,
    runSuite "Address.Chain.parse, search chains" Tests.searchChains]
