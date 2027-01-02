# Undo

To undo a change, you have to remember enough to reverse it. This sheet treats a change as
a value, which can be stored, reversed, and reasoned about.

A buffer is a `List String`. All the examples start from the buffer `a`, `b`, `c`, `d`.

## Part 1. A change as a value

An `Edit` has three fields: a position, which is the number of lines before the change, the
lines it removes, and the lines it inserts. Removing `b` and `c` and inserting `x` has
position 1, and gives `a`, `x`, `d`.

1. Define `Edit`, and write `apply`. It fails if the lines to remove aren't the ones in
   the buffer.
2. Write the edit for each of these commands, on the example buffer:
   - `2d`
   - `1a`, with the lines `x` and `y`
   - `2,3c`, with the line `x`
   - `2,3j`
   - `1m3`
3. Which of these edits can be written without looking at the buffer?
4. Write `inverse`, from an edit to the edit that reverses it.
5. Prove that if applying `e` to `b` gives `b'`, then applying the inverse of `e` to `b'`
   gives `b`.

## Part 2. Several edits

One command can make several edits. `g/[ab]/d` deletes `a`, and then deletes `b`, which has
become the first line.

6. Write these two edits as a list. Write `applyAll`, which applies a list of edits in
   order.
7. Write `inverseAll`. Check it on the list of question 6: it must give back `a`, `b`, `c`,
   `d`.
8. Prove the equivalent of question 5 for lists of edits.

## Part 3. `u`

In `ed`, `u` undoes the last command, and a second `u` undoes the first `u`.

9. Define `Editor`, with a buffer and the edits of the last command. Write `change`, which
   applies a list of edits, and `undo`.
10. Prove that if `undo` succeeds, then a second `undo` gives back the editor you started
    with.
11. Can `undo` fail on an editor that was made by calling `change` on a new one?
12. Vim can undo many commands, and redo them. Write `undo` and `redo` for an editor with
    a whole history. What happens to the commands you could redo when you make a new change?

## Part 4. The lazy way

13. Write another editor that keeps the whole previous buffer instead of the edits. How long
    is the proof of question 10 now?
14. Suppose the buffer is an `Array String`. Changing an array in place is only possible
    when nobody else holds it. What does keeping the previous buffer cost at the next
    change? `dbgTraceIfShared` prints a message when its argument is shared: use it in an
    `#eval` to check.
15. Which of the two would you choose for `ed`?
