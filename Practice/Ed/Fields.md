# Fields

`y/abc/xyz/` is a command of `sed`. It replaces every `a` with `x`, every `b` with `y` and
every `c` with `z`. `ed` doesn't have it, but it has the same difficulties as `s`: any
character can be the delimiter, and it can be escaped.

The input is a `List Char`. A parser returns a value and what is left of the input, in that
order, or an error.

## Part 1. By hand

1. Write `readField`, which takes a delimiter and an input, and reads up to the delimiter.

   | Input, with `/` as the delimiter | Field | What is left |
   |---|---|---|
   | `abc/xyz/` | `abc` | `xyz/` |
   | `a\/b/` | `a/b` | nothing |
   | `a\\/b/` | `a\` | `b/` |
   | `abc` | error | |
   | `a\b/` | error | |

2. Write `parseY`, which returns the list of pairs of characters to replace. The
   character after `y` is the delimiter, and both fields must have the same length.

   | Input | Result |
   |---|---|
   | `y/abc/xyz/` | `(a, x)`, `(b, y)`, `(c, z)` |
   | `y,/,.,` | `(/, .)` |
   | `y/ab/x/` | error |
   | `y/ab/xy/z` | error |

3. Your code has several names for what is left of the input, or one name that you redefine.
   Make the second `readField` start at the same place as the first. Does it still compile?
   What does `y/abc/xyz/` give?

## Part 2. Hiding the input

4. Define `Parser α`, the type of functions from an input to an error, or a value of type
   `α` and what is left. Write the type of `readField` with it.
5. Write two small parsers: `next`, which reads one character, and `done`, which fails if
   there is anything left.
6. Write a `Monad` instance for `Parser`.
7. Rewrite `parseY` in a `do` block. The input must not appear in it. Can you still make the
   mistake of question 3?
8. Put the two versions of `parseY` side by side. What did you gain, and what can't you see
   any more? Which one would you keep?

## Part 3. Choosing and repeating

`tr` accepts ranges: `a-cx` means `abcx`. This part adds them to `y`. It works on a
field that was already read, so there are no more delimiters or escapes.

9. Write `orElse`. It runs a first parser, and if it fails, it runs a second one from the
   same place.
10. Write `item`, which reads either a range or a single character, and returns the list of
    characters it stands for. `a-c` gives `abc`, and `x` gives `x`.
11. Write `many`, which runs a parser again and again until it fails, and returns the list
    of results. Using `partial` is fine for now. On `a-cx-`, `many item` gives `abc`, `x` and
    `-`.
12. What does `many (pure 1)` do?
13. Change `many` so that Lean accepts it without `partial`.
14. `c-a` should be an error. Make `item` refuse it. What does `many item` give on `c-a`
    now?
15. \* How could `orElse` tell that it must not try the second parser? Change `Parser` to
    make this possible.

## To finish

16. Write the function that applies `y` to a text, and try `y/a-z/A-Z/`.
17. Which of your `partial` functions in `Ed/Address.lean` could use the idea of question 13?
