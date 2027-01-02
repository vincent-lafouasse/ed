# Marks

`3kx` puts the mark `x` on line 3, and `'x` goes back to that line, even if it is now line 7.
`g/re/command` has the same problem: it finds all its lines first, and then the command
moves them around.

This sheet uses `Edit` from part 1 of the sheet on undo. Positions count from 0. All the
examples start from the buffer `a`, `b`, `c`, `d`.

## Part 1. Adjusting numbers

A mark is the position of a line. After each edit, it has to be corrected.

1. The mark is on `c`, at position 2. Where should it be after deleting `a`? After inserting
   two lines below `a`? After deleting `d`? After deleting `c`?
2. Write `shift`, which takes an edit and the position of a mark, and returns its new
   position, if the line still exists.
3. Prove it correct: if `shift` gives a new position, the line there is the one that was
   at the old position.
4. The mark is on `c`. Delete `c`, and then apply the edit that undoes it. What does `shift` say
   about the mark? Try the same thing in `ed`, with `3kx`, `3d`, `u` and `'xp`.
5. The mark is on `a`. What does `shift` say after the edits for `1m3`? What does `ed` say?
   Could a better `shift` get this right, using only the edits?

## Part 2. Lines with a name

Now each line carries an `id`, a number that no other line has and that never changes. A
mark is an `id`. A buffer also stores the next `id` to give.

6. Define these types. Write `fromTexts`, which builds a buffer from a list of strings.
7. Write `insert`, `delete` and `move`. Which of them needs new `id`s?
8. Write `find`, which gives the current position of an `id`.
9. Redo question 5 with this representation. Then question 4: what do you have to keep when a
   line is deleted, so that undoing brings its mark back too?
10. Two lines must never have the same `id`. What do you need to know about the next `id`
    for `insert` to respect this? Prove that `insert` does.

## Part 3. `g`

A command is a function that takes a position and a buffer, and returns a buffer.

11. Write a first version of `g`. It takes a condition on lines and a command, collects the
    positions of the lines that satisfy the condition, and runs the command on each
    position.
12. Use it to delete the lines `a` and `b`. What is left?
13. Write a second version that collects `id`s. What should it do when a line has
    disappeared before its turn?
14. Predict what both versions do with a command that moves its line to the top, run on
    every line. Then with a command that moves its line to the bottom.
15. Predict what the second version does with a command that deletes its line and the next
    one, run on every line. Compare with `g/./.,+1d` in `ed`.
16. \* `g/^/m0` is the traditional way to reverse a file. Prove that it does, with the second
    version.
