-- Written by Claude.

module

import Tests.Integration.Session
import Tests.Integration.Sessions
import Tests.Roadmap
import Tests.Runner

public def main (args : List String) : IO UInt32 := do
  let selection ← IO.ofExcept (Selection.parse args)
  let ed ← IO.FS.realPath (selection.ed.getD ".lake/build/bin/ed")
  runSelected selection [
    Session.runGroups ed "start and quit" Sessions.startAndQuit,
    Session.runGroups ed "printing" Sessions.printing,
    Session.runGroups ed "scrolling" Sessions.scrolling,
    Session.runGroups ed "help mode" Sessions.helping,
    Session.runGroups ed "prompt" Sessions.prompting,
    Session.runGroups ed "line numbers" Sessions.lineNumbers,
    Session.runGroups ed "errors" Sessions.errors,
    Session.runGroups ed "explaining errors" Sessions.explanations,
    Session.runGroups ed "error messages" Sessions.errorMessages,
    Session.runGroups ed "deleting" Sessions.deleting,
    Session.runGroups ed "inserting text" Sessions.inserting,
    Session.runGroups ed "joining, moving and copying" Sessions.rearranging,
    Session.runGroups ed "current line afterwards" Sessions.currentLines,
    Session.runGroups ed "more current lines afterwards" Sessions.afterwards,
    Session.runGroups ed "marks" Sessions.marking,
    Session.runGroups ed "undo" Sessions.undoing,
    Session.runGroups ed "unsaved changes" Sessions.unsavedChanges,
    Session.runGroups ed "unfinished input" Sessions.unfinishedInput,
    Session.runGroups ed "files" Sessions.files,
    Session.runGroups ed "write errors" Sessions.writeErrors,
    Session.runGroups ed "shell commands" Sessions.shell,
    Session.runGroups ed "options" Sessions.options,
    Session.runGroups ed "signals" Sessions.signals,
    Session.runGroups ed "terminals" Sessions.terminals,
    Session.runGroups ed "searches" Sessions.searching,
    Session.runGroups ed "substitutions" Sessions.substituting,
    Session.runGroups ed "global commands" Sessions.globally,
    Session.runGroups ed "interactive global commands" Sessions.interactively,
    Session.runGroups ed "regular expressions" Sessions.expressions,
    Session.runGroups ed "invalid regular expressions" Sessions.invalidExpressions,
    Session.runGroups ed "regex error messages" Sessions.regexErrorMessages,
    Session.runGroups ed "where GNU ed departs from the standard" Sessions.strictly]
