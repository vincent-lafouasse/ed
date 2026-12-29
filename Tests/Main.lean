-- Written by Claude.

module

import Tests.Infra.Instances
import Tests.Infra.TestSuite

import Tests.Integration.Suites
import Tests.Progress
import Tests.Regression
import Tests.Roadmap
import Tests.Runner
import all Tests.Instances
import all Tests.Address
import all Tests.Base
import all Tests.Command
import all Tests.Config

def helpers : List (Group Run) := [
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

def tableSuites : List (List (Group Run)) := [
  helpers,
  runGroups "Config.parse, options" Tests.options,
  runGroups "Config.parse, files" Tests.files,
  runGroups "Address.parse, symbols and marks" Tests.symbolsAndMarks,
  runGroups "Address.Chain.parse, separators" Tests.separators,
  runGroups "Command.parse, unknown letters" Tests.unknownLetters,
  runGroups "Command.parse, marks named like commands" Tests.marksNamedLikeCommands,
  runGroups "Command.parse, malformed commands" Tests.malformedCommands,
  runGroups "Command.parse, quit" Tests.quitAddresses,
  runGroups "Address.parse, line numbers" Tests.lineNumbers,
  runGroups "Address.parse, offsets" Tests.offsets,
  runGroups "Address.Chain.parse, pairs" Tests.addressPairs,
  runGroups "Address.Chain.parse, more than two addresses" Tests.moreThanTwoAddresses,
  runGroups "Address.parse, blanks" Tests.blanksInAddresses,
  runGroups "Address.Chain.parse, blanks" Tests.blanksAroundSeparators,
  runGroups "Command.parse, blanks" Tests.blanksBeforeCommandLetters,
  runGroups "Command.parse, refused suffixes" Tests.refusedSuffixes,
  runGroups "Command.parse, single addresses" Tests.singleAddresses,
  runGroups "Command.parse, defaults" Tests.commandDefaults,
  runGroups "Command.parse, ranges" Tests.ranges,
  runGroups "Command.parse, omitted sides" Tests.omittedRangeSides,
  runGroups "Command.parse, semicolons" Tests.semicolonMovesCurrentLine,
  runGroups "Command.parse, invalid lines" Tests.invalidLines,
  runGroups "Command.parse, null past the last line" Tests.nullPastLastLine,
  runGroups "Command.parse, empty buffer" Tests.linesOfEmptyBuffer,
  runGroups "Command.parse, discarded addresses" Tests.discardedAddresses,
  runGroups "Command.parse, commands without addresses" Tests.commandsWithoutAddresses,
  runGroups "Command.parse, default addresses" Tests.defaultAddresses,
  runGroups "Command.parse, given addresses" Tests.givenAddresses,
  runGroups "Command.parse, extra addresses" Tests.extraAddresses,
  runGroups "Command.parse, commands on an empty buffer" Tests.commandsOnEmptyBuffer,
  runGroups "Command.parse, suffixes" Tests.suffixes,
  runGroups "Command.parse, addressless commands" Tests.addresslessCommands,
  runGroups "Command.parse, invalid lines for a, i, =, r, z" Tests.invalidSingleLines,
  runGroups "Command.parse, invalid ranges for c, d, j, l, n, w" Tests.invalidRanges,
  runGroups "Command.parse, current line of an empty buffer" Tests.currentLineOfEmptyBuffer,
  runGroups "Command.parse, invalid lines before an argument" Tests.linesBeforeArguments,
  runGroups "Command.parse, arguments on an empty buffer" Tests.argumentsOnEmptyBuffer,
  runGroups "Command.parse, invalid destinations" Tests.invalidDestinations,
  runGroups "Command.parse, invalid arguments" Tests.invalidArguments,
  runGroups "Command.parse, file arguments" Tests.fileArguments,
  runGroups "Command.parse, marks" Tests.markArguments,
  runGroups "Command.parse, scroll counts" Tests.scrollCounts,
  runGroups "Command.parse, destinations" Tests.destinations,
  runGroups "Command.parse, regex arguments" Tests.regexArguments,
  runGroups "Config.parse, grouped options" Tests.groupedOptions,
  runGroups "Address.parse, searches" Tests.searches,
  runGroups "Address.parse, delimiters inside searches" Tests.delimitersInsideSearches,
  runGroups "Address.parse, unclosed searches" Tests.unclosedSearches,
  runGroups "Address.parse, search offsets" Tests.searchOffsets,
  runGroups "Address.Chain.parse, search chains" Tests.searchChains]

public def main (args : List String) : IO UInt32 := do
  let defaultEd ← IO.FS.realPath ".lake/build/bin/ed"
  let everySuite := (tableSuites ++ sessionSuites defaultEd).flatten.map (·.content)
  if args == ["start"] then return ← Regression.start everySuite
  if args == ["done"] then return ← Regression.finish
  if args.isEmpty && (← Regression.started) then return ← Regression.check everySuite
  let selection ← IO.ofExcept (Selection.parse args)
  unless selection.steps.isEmpty do return ← runSelected selection tableSuites
  let ed ← selection.ed.elim (pure defaultEd) (IO.FS.realPath ·)
  followRoadmap tableSuites.flatten (sessionSuites ed).flatten
