# Roadmap

Written by Claude.

First an editor that can open, change and save a file, then branches that can be taken in any order.
Each step depends only on the ones above it in the tree.

    look
    └── change
        └── save                 MVP
            ├── display
            ├── help
            ├── move
            ├── marks
            ├── undo
            ├── files
            │   └── shell
            ├── regex
            │   └── substitute
            │       └── global
            │           └── interactive
            └── robustness

## Tests

`lake test` shows how far along each step is, with the first failing tests of the current one.
A step's sessions with the real `ed` wait until the steps above it are done.

Naming a step runs its basic tests, and those of the steps above it:

    lake test -- save
    lake exe integration save

For a refactor, `start` remembers every test that passes. Until `done`, `lake test` only checks
those, and fails if one of them breaks:

    lake test -- start
    lake test
    lake test -- done

A test that needs several branches only runs when all of them are named, as in `undo global`.
Compliance tests are corner cases to leave for last. Naming a step skips them, unless
`--compliance` is given.

## MVP

### look

Open a file and read it.

- [ ] opening a file prints its size in bytes, unless `-s`
- [ ] a file that does not exist gives an empty buffer
- [ ] line addresses: `3`, `.`, `$`, offsets such as `$-2` and `+`, blanks in between
- [ ] ranges: `1,3`, `,`, `;`, and only the last two addresses count
- [ ] addresses outside the buffer, or backwards, are errors
- [ ] `p` prints and leaves the current line on the last line printed
- [ ] an empty command prints the next line
- [ ] `q`, and end of input doing the same; `Q` for now does no more than that
- [ ] `=` prints the number of the last line, `.=` of the current one, without moving
- [ ] `-p` sets the prompt
- [ ] an error prints `?` and changes nothing; at a terminal the next command still runs, otherwise
      `ed` stops there
- [ ] the exit status is not zero after an error, except at a terminal

Done when `ed` can page through a file.

### change

- [ ] `a`, `i` and `c` read text up to a line holding only `.`
- [ ] `0a` inserts before the first line
- [ ] `d`
- [ ] the current line is right after each of them, including after deleting the last line
- [ ] everything works on an empty buffer

Done when a file can be typed in from nothing.

### save

- [ ] `w` writes the whole buffer, or a range of it, and prints the size unless `-s`
- [ ] `w file`, which also becomes the remembered name if there was none
- [ ] `q` with unsaved changes prints `?` once, and quits the second time
- [ ] so does end of input, except that it quits at once; `Q` never warns

Done when `ed` can edit its own source.

## Extensions

### display

- [ ] `n` numbers lines, `l` makes invisible characters visible and folds long lines
- [ ] `z` scrolls (not in the standard)
- [ ] `p`, `l` and `n` as suffixes: `dp`, `an`. Not on `e E f q Q r w !`

### help

- [ ] `h` explains the last error
- [ ] `H` explains every error from then on, starting with the last one
- [ ] the messages are GNU ed's
- [ ] `P` turns the prompt on and off

### move

- [ ] `j` joins lines, `m` moves them, `t` copies them
- [ ] address 0 is a valid destination
- [ ] moving lines inside themselves is an error

### marks

- [ ] `k` marks a line with a lowercase letter, `'a` goes back to it
- [ ] a mark follows its line when it moves, and dies with it

### undo

- [ ] `u` undoes the last command that changed the buffer, current line included
- [ ] a second `u` undoes the first

`g`, `v`, `G` and `V` each count as one change.

### files

- [ ] `f` prints or sets the remembered name
- [ ] `e` replaces the buffer, warning about unsaved changes like `q`; `E` does not warn
- [ ] `r` reads a file in after a line
- [ ] a file that cannot be read or written is an error, and leaves the buffer alone

#### shell

- [ ] `!command`, `!!` to repeat it, `%` for the remembered name
- [ ] `r !command`, `e !command`, `w !command`, none of which change the remembered name

### regex

The largest step by far. It can be built and tested on its own before `ed` uses it.

- [ ] literals, `.`, `^`, `$`, `*`
- [ ] brackets: `[abc]`, `[a-z]`, `[^a]`, `[[:alpha:]]`
- [ ] groups `\(\)`, back-references `\1`, intervals `\{2,3\}`
- [ ] the longest of the leftmost matches wins
- [ ] `/re/` and `?re?` as addresses, wrapping around the buffer
- [ ] an empty regex means the last one used
- [ ] any delimiter inside a search can be escaped

#### substitute

- [ ] `s/re/text/`, with any delimiter
- [ ] `&` and `\1` in the replacement, `%` alone for the previous one
- [ ] an escaped newline splits the line
- [ ] flags: a count, `g`, and `l`, `n`, `p`
- [ ] no match anywhere is an error

#### global

- [ ] `g/re/commands` on matching lines, `v` on the others
- [ ] matching lines are all found before any command runs
- [ ] several commands, one per line, each line but the last ending in `\`; text for `a`, `i`, `c` too
- [ ] `p` when there are no commands
- [ ] nesting is an error

#### interactive

- [ ] `G` and `V` show each line and ask for a command
- [ ] an empty answer does nothing, `&` repeats the last command

### robustness

- [ ] Ctrl-C abandons the current command, prints `?`, and keeps the buffer
- [ ] a hangup saves unsaved changes to `ed.hup`, here or in the home directory
- [ ] on a terminal, an error throws away what was typed ahead
- [ ] a failed write, such as on a full disk, is an error
- [ ] grouped options: `-sp '> '`, `-p'> '`

## Someday

Outside the standard, in no particular order.

- a startup file for interactive sessions
- line editing and history
- output limited to 100 baud
- a guard that stops the build if `main` depends on `sorry`; `#print axioms` misses the bodies of
  `partial` functions, and `import Main` finds the one from `lean-fmt`
- tests that track allocations: a count that doesn't grow with the input (`IO.getNumHeartbeats`,
  small allocations only), and buffers that are reused (`ptrAddrUnsafe`); compiled code only, on
  input Lean can't compute in advance

And maybe, below everything else:

- editing binary files, cut into fixed-width lines and shown in hex
