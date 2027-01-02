# Undo

To undo a change, you have to remember enough to reverse it. This sheet treats a change as
a value, which can be stored, reversed, and reasoned about.

A buffer is a `List String`. All the examples start from the buffer `a`, `b`, `c`, `d`.

## Part 1. A change as a value

There are two kinds of `Edit`:

- `delete pos nLines` leaves the first `pos` lines alone, and removes the next `nLines`;
- `insert pos lines` leaves the first `pos` lines alone, and puts `lines` right after them.

`pos` is a count, not an `ed` line number. The rest of the buffer stays as it is. An edit never
fails: it does what it can, and ignores what goes past the end of the buffer.

| Edit | Result |
|---|---|
| `delete 1 2` | `a`, `d` |
| `insert 1 [x, y]` | `a`, `x`, `y`, `b`, `c`, `d` |
| `insert 4 [x]` | `a`, `b`, `c`, `d`, `x` |
| `delete 3 5` | `a`, `b`, `c` |
| `insert 7 [x]` | `a`, `b`, `c`, `d`, `x` |

1. Define `Edit`.
2. Write `apply`. It takes an edit and a buffer, and returns the new buffer, and the edit that
   undoes the change.
3. Why does `apply` return this second edit, instead of leaving it to a function that only
   takes an edit?
4. Prove that applying an edit, and then the edit that undoes it, gives back the original
   buffer.
5. Apply `delete 3 5`, and then the edit that undoes it. This second `apply` returns an edit
   too. Is it `delete 3 5`?

## Part 2. Several edits

One command can make several edits. `g/[ab]/d` deletes `a`, and then deletes `b`, which has
become the first line. Each edit applies to the buffer that the previous one left.

6. Write the list of edits for each of these commands, on the example buffer:
   - `g/[ab]/d`
   - `2,3c`, with the line `x`
   - `2,3j`
   - `1m3`
7. Which of these lists can be written without looking at the text of the buffer?
8. Write `applyAll`, which applies a list of edits in order. It returns the new buffer, and the
   list of edits that undoes everything. Check it on the lists of question 6.
9. Prove the equivalent of question 4 for `applyAll`.

## Part 3. `u`

In `ed`, `u` undoes the last command, and a second `u` undoes the first `u`.

10. Define `Editor`, with a buffer and the edits that undo the last command. Write `change`,
    which applies a list of edits, and `undo`.
11. Prove that two `undo`s in a row give back the same buffer.
12. Do they also give back the same `Editor`? Prove it, or find an editor for which they don't.
13. Vim can undo many commands, and redo them. Write `undo` and `redo` for an editor with
    a whole history. What happens to the commands you could redo when you make a new change?

## Part 4. The lazy way

14. Write another editor that keeps the whole previous buffer instead of the edits. How long
    is the proof of question 11 now?
15. Suppose the buffer is an `Array String`. Changing an array in place is only possible
    when nobody else holds it. What does keeping the previous buffer cost at the next
    change? `dbgTraceIfShared` prints a message when its argument is shared: use it in an
    `#eval` to check.
16. Which of the two would you choose for `ed`?
