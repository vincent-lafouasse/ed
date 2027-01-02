# Derivatives

This matcher reads the text once, from left to right, and never goes back. After each
character, it replaces the regex with another one: what is left to match.

The regexes are: one that matches nothing at all, one that matches only the empty text, a
character, any character, one regex then another, a choice between two regexes, and a
repetition. Write them as an inductive type. A text is a `List Char`.

In this sheet, a regex matches a **whole** text.

## Part 1. What is a match?

1. Define `Matches r s`, the proposition that the regex `r` matches the text `s`, as an
   inductive type. Write one rule at a time: in which cases does `ab` match a text? `a*`?
2. Prove that `ab*` matches `abb`.
3. Write `nullable`, a function that says whether a regex matches the empty text.
4. Prove that `nullable` is right.

## Part 2. The derivative

The derivative of `r` by a character `c` is a regex that matches `s` exactly when `r` matches
`c` followed by `s`. For example, the derivative of `abc` by `a` is `bc`, and its derivative
by `b` matches nothing.

5. On paper, find the derivatives by `a` of these regexes:
   - `a`
   - `a*`
   - a choice between `ab` and `ac`
   - `a*b`
   - `b*a`
6. Write `derivative`.
7. Write `accepts`, which says whether a regex matches a text. Try it on `ab*`.

## Part 3. The proof

8. Prove that if the derivative of `r` by `c` matches `s`, then `r` matches `c :: s`.
9. Prove the other direction.
10. Deduce that `accepts` is right.
11. Write an instance of `Decidable (Matches r s)`. Then prove question 2 again, with
    `decide`.

## Part 4. Making it usable

12. Write `size`, which counts the constructors in a regex. Print the sizes of the regexes
    you go through when `a*` reads `aaaa`. What is going on?
13. Some regexes can be replaced with smaller ones that match the same texts. Find some
    rules, and use them in `derivative`. With `a*`, the size should now stay the same.
14. How much of the proof do you have to repair?
15. \* With `a*a*a*b`, the size probably still grows. Find more rules, until it stops.
16. `ed` needs the longest match at the start of a text. Write a function that finds its
    length, and reads the text only once. With `a*\(ab\)*` on `aab`, it is 3.

## Part 5. What it can't do

`ed` also has back-references: `\(a*\)b\1` matches `b`, `aba`, `aabaa`, and so on.

17. On paper: after reading some `a`s, what is left to match? Show that the answer is different
    for each number of `a`s.
18. A regex without back-references only has a finite number of derivatives, if you count the
    ones that match the same texts as one. What can you conclude?
19. How would you use this matcher in an `ed` that must support `\1`?
