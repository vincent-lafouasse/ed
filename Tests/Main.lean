-- Written by Claude.

module

import Tests.Infra.Instances

import Tests.Runner
import all Tests.Instances
import all Tests.Address
import all Tests.Base
import all Tests.Command
import all Tests.Config

public def main : IO UInt32 :=
  runUntilFailure [
    runSuite "String.popFront" Tests.withoutFirstCharacter,
    runSuite "String.pop" Tests.withoutLastCharacter,
    runSuite "String.Slice.popFront" Tests.sliceWithoutFirstCharacter,
    runSuite "String.Slice.pop" Tests.sliceWithoutLastCharacter,
    runSuite "Combinator.either" Tests.eitherPredicate,
    runSuite "Combinator.both" Tests.bothPredicates,
    runSuite "Combinator.not" Tests.negatedPredicate,
    runSuite "Bool.thenSome" Tests.someWhenTrue,
    runSuite "Bool.then" Tests.lazilySomeWhenTrue,
    runSuite "Bool.okOr" Tests.errorWhenFalse,
    runSuite "Bool.okOrElse" Tests.lazyErrorWhenFalse,
    runSuite "Option.okOr" Tests.errorWhenNone,
    runSuite "Option.okOrElse" Tests.lazyErrorWhenNone,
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
    runSuite "Command.Raw.resolve, suffixes" Tests.suffixes,
    runSuite "Command.Raw.resolve, addressless commands" Tests.addresslessCommands,
    runSuite "Command.Raw.resolve, invalid lines for a, i, =, r, z" Tests.invalidSingleLines,
    runSuite "Command.Raw.resolve, invalid ranges for c, d, j, l, n, w" Tests.invalidRanges,
    runSuite "Command.Raw.resolve, current line of an empty buffer" Tests.currentLineOfEmptyBuffer,
    runSuite "Command.Raw.parse, arguments" Tests.commandArguments,
    runSuite "Command.Raw.resolve, invalid lines before an argument" Tests.linesBeforeArguments,
    runSuite "Command.Raw.resolve, arguments on an empty buffer" Tests.argumentsOnEmptyBuffer,
    runSuite "Command.Raw.resolve, invalid destinations" Tests.invalidDestinations,
    runSuite "Command.Raw.resolve, invalid arguments" Tests.invalidArguments,
    runSuite "Command.Raw.resolve, file arguments" Tests.fileArguments,
    runSuite "Command.Raw.resolve, marks" Tests.markArguments,
    runSuite "Command.Raw.resolve, scroll counts" Tests.scrollCounts,
    runSuite "Command.Raw.resolve, destinations" Tests.destinations,
    runSuite "Command.Raw.resolve, regex arguments" Tests.regexArguments,
    runSuite "Config.parse, grouped options" Tests.groupedOptions,
    runSuite "Address.parse, searches" Tests.searches,
    runSuite "Address.parse, delimiters inside searches" Tests.delimitersInsideSearches,
    runSuite "Address.parse, unclosed searches" Tests.unclosedSearches,
    runSuite "Address.parse, search offsets" Tests.searchOffsets,
    runSuite "Address.Chain.parse, search chains" Tests.searchChains]
