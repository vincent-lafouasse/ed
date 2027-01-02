# Listing

`l` prints a line so that nothing in it is invisible: a tab is shown as `\t`. The output
is only worth reading if two different lines never look the same.

A text is a `List UInt8`. `"a\tb".toUTF8.toList` gives you one.

## Part 1. Escaping

Three bytes are escaped. Every other byte is left alone.

| Byte | Shown as |
|---|---|
| 9, tab | `\t` |
| 7, bell | `\a` |
| 92, backslash | `\\` |

1. Write `escape`, from a text to a text.
2. Suppose you forget the rule for the backslash. Find two different texts that are
   then shown the same way.
3. Write `unescape`, which goes back. Its result is an `Option`, because of texts such
   as `\q`.
4. State that `unescape` recovers any text from its escaped form, and prove it.
5. Deduce that two different texts are never shown the same way.
6. Find a text that `unescape` accepts, but that `escape` never produces.

## Part 2. Folding

`l` also cuts long lines into rows. Every row except the last ends with an extra `\`. With
at most 3 bytes per row, not counting that `\`, the text `ab⇥cd` (where `⇥` is a tab) gives:

```
ab\
\tc\
d
```

7. In this example, why does the first row stop after `ab`?
8. Write `fold`, which takes a width and a text that isn't escaped yet, and returns the
   list of rows.
9. What is the smallest width that makes sense? What does your function do below it?
10. Write `unfold`, which joins the rows back into the escaped text.
11. Prove that unfolding the rows of a text gives `escape` of that text. Does the proof
    need to know that the rows are short enough?

## Part 3. Every byte

The real `l` also shows each unprintable byte as a backslash and three octal digits. The
byte 1 is shown as `\001`, and `é`, which is two bytes, as `\303\251`. The printable bytes
are those from 32 to 126.

12. Add this rule to `escape` and `unescape`. What should `unescape` do with `\777`?
13. What is the smallest width for `fold` now?
14. \* Repair the proof of question 4.
