# What the tests leave out

Written by Claude.

Expectations come from POSIX. Where it is unclear, they come from GNU ed 1.22.6.

    lake test
    lake exe integration
    lake exe integration --ed /opt/homebrew/opt/ed/bin/ged

Both runners stop at the first failing suite.

## Waiting on ed

These can be tested once the code exists.

| What | Waiting for | Then |
|---|---|---|
| `.edrc`, or whatever sets the interactive defaults | a decision on its name, place and syntax | give `HOME` a startup file in a session's `setup`; check that `-s` scripts are unaffected |
| `Address.ParseError.unimplementedSearch`, the FIXME lines | nothing: they are stopgaps | delete them; the real behaviour is already covered by the search and argument suites |
| which `Command.Error` gives which message | something that turns an error into its message | a unit table; until then the "error messages" sessions check the wording |
| the regex engine on its own | its types | unit tables for parsing and matching; until then only sessions check it |
| the buffer, undo and global commands on their own | their types | unit tables; until then only sessions check them |

## Needs more than the driver has

| What | Why not now | How |
|---|---|---|
| SIGINT in the middle of a long `g`, `s`, read or write | the signal has to land while ed is busy, which depends on the machine's speed | a hook that pauses ed at a known point, or a read from a FIFO the driver holds open |
| reading from a FIFO | an ed that never opens it leaves the writer behind, holding the output open | have the driver own the writer and kill it |
| a disk that fills up halfway through a write | `ulimit -f 0` only covers failing from the first byte | a larger `ulimit -f`, once it is decided what the file should hold afterwards |
| a read error halfway through a file | no portable way to cause one | a faulty filesystem (FUSE), or injecting the error below `State` |
| closing the terminal, as opposed to receiving SIGHUP | the driver cannot close the terminal while keeping the output | a pseudoterminal owned by the driver |
| stopping with Ctrl-Z and resuming | needs a job-control shell on the terminal | same |
| the terminal being resized during `z` | needs to change the size mid-session | same |
| running out of memory | macOS does not enforce a memory limit | run on Linux with `ulimit -v` |
| speed and memory on huge files | there is no agreed limit | time a session on a generated file, once there is one |

## Only partly checked

| What | Checked | Not checked |
|---|---|---|
| `l` on long lines | it folds, and unfolding gives the line back | the width: the standard leaves it open |
| stderr | whether anything was written | the wording: it is system-dependent |
| exit status | zero or not, except after an error at a terminal, where GNU ed differs | the value: the standard only says `>0` |
| SIGINT | `?` on a line of its own | the newline GNU ed prints first; only the last suite is strict |
| output bytes that are not UTF-8 | through `l`, which escapes them | through `p`: the driver replaces them, so a filter such as `od` is needed |
| timing | sessions pause 150 ms around signals and terminal input | a very slow machine could need more: `pauseLength` |
| hangs | ed is killed after 10 seconds: `secondsAllowed` | a child it leaves behind can still hold the output open |

## Where GNU ed departs from the standard

The last integration suite follows the standard, so GNU ed is expected to fail all of it.
One exception: quitting a terminal session after an error gives 0, like macOS ed. The standard and GNU
ed say `>0`.

| Session | Standard | GNU ed |
|---|---|---|
| error when input is not a terminal | allows stopping, as this ed does | runs the rest, also allowed |
| error on a terminal with more input typed ahead | discards that input | runs it |
| SIGINT, by signal and by Ctrl-C | prints `?` | prints an empty line, then `?` |
| `-p ''` | an empty prompt | refuses to start |
| starting on an unreadable file | exit status `>0` | 0 |
| `s/e*/X/g`, `s/x*/-/g` | replaces empty matches | an error |

## Left out on purpose

| What | Why |
|---|---|
| locales, collation, translated messages | not supported by this ed |
| the text of macOS ed's messages | GNU ed is the reference |
| GNU extensions other than `z` and its messages: `x`, `y`, `#`, `-E`, `-r`, `-l`, `s` with `I` | not in the standard |
| the operand `-` | an old spelling of `-s`, no longer in the standard |
| filenames containing a newline | the standard encourages refusing them, but does not require it |
| NUL bytes in commands, input that is not text | undefined |
| two eds editing one file | unspecified |
| output closed early, as in `ed file \| true` | unspecified |
| standard input closed before starting | unspecified |

## The machine

- Terminal sessions use `script -q /dev/null command`, the macOS and BSD form. Linux needs
  `script -qec command /dev/null`.
- Sessions on unreadable or read-only files fail when run as root, who can open anything.
