# Pager

`more` shows a file page by page. It's a program that talks to someone, like `ed`, and
talking is what makes such a program hard to test.

The pager prints a page, then reads a line:

- an empty line shows the next page;
- `q` stops, and so does the end of the input;
- anything else shows the next page too, for now.

It also stops by itself after the last page, without reading a line.

## Part 1. In `IO`

1. Write `pager`, which takes the number of lines per page and the lines of the file, and runs
   in `IO`.
2. Does Lean accept it without `partial`? What happens with zero lines per page?
3. Try to write a `#guard` that checks that `q` stops the pager.

## Part 2. In any monad

The pager only needs two operations: reading a line, which can fail at the end of the input,
and printing a line.

4. Define a class `Console m` with these two operations, and write its instance for `IO`.
5. Change the type of `pager` so that it runs in any monad with a `Console`. What can this
   new version no longer do, compared with the one in `IO`?
6. Now write a monad that only pretends. It has a list of lines that someone will type, and it
   keeps everything that was typed and printed, in order. Define the type, its `Monad`
   instance and its `Console` instance.
7. Write guards for `pager`. With five lines, `1` to `5`, two lines per page, and two empty
   lines typed, the session is:

   ```
   printed 1
   printed 2
   typed   (empty)
   printed 3
   printed 4
   typed   (empty)
   printed 5
   ```

8. Write a guard for `q`, and one for an input that ends too early.

## Part 3. Without a monad

The pager can also be an ordinary function. It takes the current state and the line that was
typed, and returns the new state and the lines to print.

9. Define the type of the states, and write this function, `step`. How do you represent a
   pager that has stopped?
10. Write the loop that runs `step` in `IO`, and a function that runs it on a list of typed
    lines. Check the session of question 7.

Now add a command. When `s` is typed, the pager prints `name?`, reads a name, and prints
`saved to` followed by the name. It doesn't change the page.

11. Add `s` to the version of part 2.
12. Add `s` to `step`. What did you have to add to the states, and why wasn't it needed in the
    other version?
13. In `ed`, `a` reads lines until a single `.`. Which version would you rather add it to?
14. Which version lets you stop in the middle of a session, save everything, and continue
    tomorrow?

## Part 4. Files

15. Add an operation to `Console` that reads a file, which may not exist. Write it for `IO` and
    for your pretend monad.
16. Write `more`, which takes the name of a file, and prints `?` if it can't read it. Write a
    guard for a missing file, without touching the disk.
