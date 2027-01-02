# Matching

`a*` matches the start of `aab` in three ways: `aa`, `a`, or nothing. A matcher doesn't know
which one is right until it has tried the rest of the regex. `Many` can hold all of them.

Copy `Many` from `Practice/Monads.lean`. A regex is one of these:

| Regex | In `ed` |
|---|---|
| a character | `a` |
| any character | `.` |
| one regex, then another | `ab` |
| a regex repeated, zero times or more | `a*` |

Write the regexes as values of an inductive type. There is no parser in this sheet.

## Part 1. Every way to match

`run` takes a regex and a text. It returns every way to match the **start** of the text. Each
result is what is left of the text after the match.

1. Write `run` for the first three cases. Put `.empty` for the last one.

   | Regex | Text | Results |
   |---|---|---|
   | `a` | `ba` | none |
   | `a.` | `abc` | `c` |

2. Add the repetition, with the longest match first. Use `partial` if Lean complains.

   | Regex | Text | Results |
   |---|---|---|
   | `a*` | `aab` | `b`, `ab`, `aab` |
   | `.*b` | `abab` | nothing left, `ab` |

3. Predict what `run` does with `\(a*\)*` on `aab`, which is a repetition of a repetition.
   Then try it.
4. Repair it. Can you remove `partial` now?

## Part 2. Finding a match

5. Write `find`, which takes a regex and a text, and looks for a match anywhere in the text. It
   returns the text before the match, the match, and the text after it. If several matches
   start at the same place, take the first result of `run`.
6. Use `find` with `a*\(ab\)*` on `aab`. Then ask `ed`, with `s/a*\(ab\)*/X/`. What is the
   rule of `ed`? Change `find` to follow it.
7. Use `find` with `z*` on `aab`. Is the answer reasonable?
8. \* Write `s` with the flag `g`, which replaces every match. Check that `s/a*/X/g` turns
   `baac` into `XbXcX`.

## Part 3. Back-references

`\(a*\)b\1` matches some `a`s, then a `b`, then the same `a`s again. Add two cases to the
regex: a group with its number, and a reference to a group.

9. To match a reference, `run` needs to know more than the text that is left. Define a type
   for what it needs, and change `run` to take it and return it. Which cases do you have to
   rewrite, and which ones only need a new type?

   | Regex | Text | Before, match, after |
   |---|---|---|
   | `\(a*\)b\1` | `aabaa` | nothing, `aabaa`, nothing |
   | `\(a*\)b\1` | `aaba` | `a`, `aba`, nothing |
   | `\(.*\)\1` | `abab` | nothing, `abab`, nothing |

10. In the second row, the matcher first tries to put both `a`s in the group. What makes it
    forget this choice?

## Part 4. The cost

11. Sometimes the first result is enough. Put a `dbg_trace` in a function `f` that returns
    one result, and ask for the first result of `bind' xs f`, where `xs` has three values.
    How many times does `f` run? How many times should it?
12. Repair `union` and `bind'`. If `f` still runs too often, look at how you ask for the first
    result.
13. Count the calls to `run` for `a*b`, `a*a*b`, `a*a*a*b` and so on, on a text of twenty `a`s.
    Why does it grow so fast, when the answer is always "no"?

The sheet on derivatives solves the problem of question 13.
