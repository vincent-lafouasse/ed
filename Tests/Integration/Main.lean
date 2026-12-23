-- Written by Claude.

module

import Tests.Integration.Session
import Tests.Integration.Sessions
import Tests.Runner

public def main (args : List String) : IO UInt32 := do
  let ed ← IO.FS.realPath (args.head?.getD ".lake/build/bin/ed")
  runUntilFailure [
    Session.runAll ed "start and quit" Sessions.startAndQuit,
    Session.runAll ed "printing" Sessions.printing,
    Session.runAll ed "scrolling" Sessions.scrolling,
    Session.runAll ed "help mode" Sessions.helping,
    Session.runAll ed "prompt" Sessions.prompting,
    Session.runAll ed "line numbers" Sessions.lineNumbers,
    Session.runAll ed "errors" Sessions.errors,
    Session.runAll ed "explaining errors" Sessions.explanations,
    Session.runAll ed "error messages" Sessions.errorMessages,
    Session.runAll ed "deleting" Sessions.deleting,
    Session.runAll ed "inserting text" Sessions.inserting,
    Session.runAll ed "joining, moving and copying" Sessions.rearranging,
    Session.runAll ed "current line afterwards" Sessions.currentLines,
    Session.runAll ed "more current lines afterwards" Sessions.afterwards,
    Session.runAll ed "marks" Sessions.marking,
    Session.runAll ed "undo" Sessions.undoing,
    Session.runAll ed "unsaved changes" Sessions.unsavedChanges,
    Session.runAll ed "unfinished input" Sessions.unfinishedInput,
    Session.runAll ed "files" Sessions.files,
    Session.runAll ed "write errors" Sessions.writeErrors,
    Session.runAll ed "shell commands" Sessions.shell,
    Session.runAll ed "options" Sessions.options,
    Session.runAll ed "signals" Sessions.signals,
    Session.runAll ed "terminals" Sessions.terminals,
    Session.runAll ed "searches" Sessions.searching,
    Session.runAll ed "substitutions" Sessions.substituting,
    Session.runAll ed "global commands" Sessions.globally,
    Session.runAll ed "interactive global commands" Sessions.interactively,
    Session.runAll ed "regular expressions" Sessions.expressions,
    Session.runAll ed "invalid regular expressions" Sessions.invalidExpressions,
    Session.runAll ed "regex error messages" Sessions.regexErrorMessages,
    Session.runAll ed "where GNU ed departs from the standard" Sessions.strictly]
