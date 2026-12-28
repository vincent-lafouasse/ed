-- Written by Claude.

module

import Tests.Infra.Instances
import Tests.Infra.TestSuite

import Tests.Integration.Suites
import Tests.Progress
import Tests.Roadmap
import Tests.Runner
import all Tests.Instances
import all Tests.Address
import all Tests.Base
import all Tests.Command
import all Tests.Config

open TestSuite in
def helpers : List (Group (IO Summary)) := [
  .basic [.look] (runSuite "String.popFront" Tests.withoutFirstCharacter),
  .basic [.look] (runSuite "String.pop" Tests.withoutLastCharacter),
  .basic [.look] (runSuite "String.Slice.popFront" Tests.sliceWithoutFirstCharacter),
  .basic [.look] (runSuite "String.Slice.pop" Tests.sliceWithoutLastCharacter),
  .basic [.look] (runSuite "Combinator.either" Tests.eitherPredicate),
  .basic [.look] (runSuite "Combinator.both" Tests.bothPredicates),
  .basic [.look] (runSuite "Combinator.not" Tests.negatedPredicate),
  .basic [.look] (runSuite "Bool.thenSome" Tests.someWhenTrue),
  .basic [.look] (runSuite "Bool.then" Tests.lazilySomeWhenTrue),
  .basic [.look] (runSuite "Bool.okOr" Tests.errorWhenFalse),
  .basic [.look] (runSuite "Bool.okOrElse" Tests.lazyErrorWhenFalse),
  .basic [.look] (runSuite "Option.okOr" Tests.errorWhenNone),
  .basic [.look] (runSuite "Option.okOrElse" Tests.lazyErrorWhenNone)]

open TestSuite in
def tableSuites : List (List (Group (IO Summary))) := [
  helpers,
  runGroups "Config.parse, options" Tests.options,
  runGroups "Config.parse, files" Tests.files,
  runGroups "Address.parse, symbols and marks" Tests.symbolsAndMarks,
  runGroups "Address.Chain.parse, separators" Tests.separators,
  runGroups "Command.Kind.parse, every command" Tests.commandKinds,
  runGroups "Command.Kind.parse, unknown letters" Tests.unknownLetters,
  runGroups "Command.Raw.parse, command letters" Tests.commandLetters,
  runGroups "Command.Raw.parse, malformed commands" Tests.malformedCommands,
  runGroups "Command.Raw.resolve, quit" Tests.quitAddresses,
  runGroups "Address.parse, line numbers" Tests.lineNumbers,
  runGroups "Address.parse, offsets" Tests.offsets,
  runGroups "Address.Chain.parse, pairs" Tests.addressPairs,
  runGroups "Address.Chain.parse, more than two addresses" Tests.moreThanTwoAddresses,
  runGroups "Address.parse, blanks" Tests.blanksInAddresses,
  runGroups "Address.Chain.parse, blanks" Tests.blanksAroundSeparators,
  runGroups "Command.Raw.parse, blanks" Tests.blanksBeforeCommandLetters,
  runGroups "Command.Raw.parse, print suffixes" Tests.printSuffixes,
  runGroups "Command.Raw.parse, suffixed commands" Tests.suffixedCommands,
  runGroups "Command.Raw.parse, refused suffixes" Tests.refusedSuffixes,
  runGroups "Command.Raw.resolve, single addresses" Tests.singleAddresses,
  runGroups "Command.Raw.resolve, defaults" Tests.commandDefaults,
  runGroups "Command.Raw.resolve, ranges" Tests.ranges,
  runGroups "Command.Raw.resolve, omitted sides" Tests.omittedRangeSides,
  runGroups "Command.Raw.resolve, semicolons" Tests.semicolonMovesCurrentLine,
  runGroups "Command.Raw.resolve, invalid lines" Tests.invalidLines,
  runGroups "Command.Raw.resolve, null past the last line" Tests.nullPastLastLine,
  runGroups "Command.Raw.resolve, empty buffer" Tests.linesOfEmptyBuffer,
  runGroups "Command.Raw.resolve, discarded addresses" Tests.discardedAddresses,
  runGroups "Command.Raw.resolve, commands without addresses" Tests.commandsWithoutAddresses,
  runGroups "Command.Raw.resolve, default addresses" Tests.defaultAddresses,
  runGroups "Command.Raw.resolve, given addresses" Tests.givenAddresses,
  runGroups "Command.Raw.resolve, extra addresses" Tests.extraAddresses,
  runGroups "Command.Raw.resolve, commands on an empty buffer" Tests.commandsOnEmptyBuffer,
  runGroups "Command.Raw.resolve, suffixes" Tests.suffixes,
  runGroups "Command.Raw.resolve, addressless commands" Tests.addresslessCommands,
  runGroups "Command.Raw.resolve, invalid lines for a, i, =, r, z" Tests.invalidSingleLines,
  runGroups "Command.Raw.resolve, invalid ranges for c, d, j, l, n, w" Tests.invalidRanges,
  runGroups "Command.Raw.resolve, current line of an empty buffer" Tests.currentLineOfEmptyBuffer,
  runGroups "Command.Raw.parse, arguments" Tests.commandArguments,
  runGroups "Command.Raw.resolve, invalid lines before an argument" Tests.linesBeforeArguments,
  runGroups "Command.Raw.resolve, arguments on an empty buffer" Tests.argumentsOnEmptyBuffer,
  runGroups "Command.Raw.resolve, invalid destinations" Tests.invalidDestinations,
  runGroups "Command.Raw.resolve, invalid arguments" Tests.invalidArguments,
  runGroups "Command.Raw.resolve, file arguments" Tests.fileArguments,
  runGroups "Command.Raw.resolve, marks" Tests.markArguments,
  runGroups "Command.Raw.resolve, scroll counts" Tests.scrollCounts,
  runGroups "Command.Raw.resolve, destinations" Tests.destinations,
  runGroups "Command.Raw.resolve, regex arguments" Tests.regexArguments,
  runGroups "Config.parse, grouped options" Tests.groupedOptions,
  runGroups "Address.parse, searches" Tests.searches,
  runGroups "Address.parse, delimiters inside searches" Tests.delimitersInsideSearches,
  runGroups "Address.parse, unclosed searches" Tests.unclosedSearches,
  runGroups "Address.parse, search offsets" Tests.searchOffsets,
  runGroups "Address.Chain.parse, search chains" Tests.searchChains]

public def main (args : List String) : IO UInt32 := do
  let selection ← IO.ofExcept (Selection.parse args)
  unless selection.steps.isEmpty do return ← runSelected selection tableSuites
  let ed ← IO.FS.realPath (selection.ed.getD ".lake/build/bin/ed")
  followRoadmap tableSuites.flatten (sessionSuites ed).flatten
