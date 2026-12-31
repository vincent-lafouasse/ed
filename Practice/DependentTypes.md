# Dependent types, as exercises

Parts 1, 3, 4 and 5 follow chapter 7 of *Functional Programming in Lean*:
<https://lean-lang.org/functional_programming_in_lean/Programming-with-Dependent-Types/>.
Parts 2 and 6 and the theory sections go further.

- Work in your own namespace, and write your own version of every type named here.
  Only the basic types are Lean's: numbers, strings, booleans, lists, pairs, `⊕`,
  `Unit` and `Empty`.
- `Option`, `Except`, the class `Monad` and the subtypes `{x : α // p x}` can be
  Lean's here: you already wrote your own.
- Don't use `deriving`. When you need to compare or print the values of a type you
  defined, write the `BEq`, `Repr` or `ToString` instance yourself.
- When you are stuck, put `_` where the missing expression goes, and read the type
  that Lean expects.
- "Prove" means in Lean if you can, on paper otherwise.
- "Predict" means write down your answer before running the code.
- Questions marked \* are harder, and can be skipped.

---

## Part 1. Lists with a length

### Problem 1. `Vect`

1. Define `Vect α n`, the type of lists of exactly `n` elements of type `α`. The
   length is part of the type. Which constructor can build a `Vect α 0`? A
   `Vect α (n + 1)`?
2. Write a value of type `Vect String 3`. Then write one with two elements and the
   same type, and read the error.
3. Write `toList`, and a `Repr` or `ToString` instance.
4. Write `replicate`, which makes a vector with `n` copies of an element. Then
   change it so that it makes one copy too many. What does Lean say?
5. Write `head` and `tail` for non-empty vectors. They don't return an `Option`.
   Why does Lean accept a `match` with a single case?
6. Write `ofList`, which turns a list into a vector. What is its length, in the
   type of the result?
7. Prove that the length of `toList v` is `n`, if `v` is a `Vect α n`.

### Problem 2. Functions on vectors

For each function, write the type first. Then, before you write the function, look
for a wrong function with the same type.

1. Write `map`, `zipWith` and `unzip`. Compare the number of cases of `zipWith`
   with the version for lists.
2. Write `push`, which adds an element at the end.
3. Write `reverse`, using `push`.
4. Write `take` and `drop`, which take a number `n` and a vector of length `k + n`.
   Try again with length `n + k`. Read the error, but don't try to fix it: this is
   the subject of Problem 18.
5. Write `last`, for non-empty vectors.
6. A matrix with m rows and n columns is a `Vect (Vect α n) m`. Write `transpose`.
   What is the result for a matrix with no row and three columns?
7. Write the product of two matrices of numbers. Which mistakes are now
   impossible?
8. State a property that your `reverse` satisfies, but not the wrong function you
   found. Can another wrong function satisfy it too?

### Problem 3. `Fin`

1. Define `Fin n`, a type with exactly `n` values, as an indexed family with two
   constructors. Hint: write down the values of `Fin 1`, `Fin 2` and `Fin 3`, and
   look for a zero and a successor.
2. Write a function `Fin 0 → α`, for any `α`.
3. Write `get`, which takes a `Vect α n` and a `Fin n`, and returns an `α`.
4. Write `tabulate`, which takes a function `Fin n → α` and returns a `Vect α n`.
5. Prove that `get` and `tabulate` are inverses of each other.
6. Use question 5 to give `Vect · n` an `Applicative` instance. Which instance of
   the sheet on functors is it? Compare its `pure` with question 7.4 of that sheet.
7. Write the conversions between your `Fin` and `Nat`. The one from `Nat` can fail.
8. Print Lean's `Fin`. What are the advantages of each definition?

### Theory 1

1. In `Vect α n`, why is `α` written before the colon and `Nat` after it?
2. In a function that takes `n : Nat`, try to write a vector of type `Vect String n`
   with a constructor, without a `match` on `n`. Why does Lean refuse both
   constructors? Why does it work after the `match`?
3. How many values are there in `Vect Bool n`? In `Fin n → Bool`? In
   `Vect (Fin m) n`?
4. Write `filter` for vectors: it keeps the elements that satisfy a condition. The
   length of the result isn't known in advance, so its type can't contain it. Define
   a type that contains a number `n` and a vector of length `n`, and return it.
   Compare this type with `∃`.

---

## Part 2. Other families

### Problem 4. Perfect trees

1. Define the type of binary trees where every branch has the same depth `n`, and
   the elements are in the leaves. `n` is part of the type.
2. Prove that such a tree has 2ⁿ elements.
3. Write a function that builds the tree of depth `n` containing the numbers from
   0 to 2ⁿ − 1, from left to right.
4. Write `get`, which takes a path from the root: a `Vect Bool n`. Why can't it
   fail?
5. Define a type of trees where the depths of the two sides differ by at most one.
   How many constructors do you need?

### Problem 5. Expressions with types

The expressions have integers, booleans, addition, comparison and `if`.

1. Define them as an ordinary inductive type, where `1 + true` can be written.
   Write an evaluator. What does it return for `1 + true`?
2. Define the two types of the language, `int` and `bool`, as data. Then define
   `Expr t`, the expressions of type `t`, so that `1 + true` can't be written.
3. Write a function that gives the Lean type for each of the two types. Write an
   evaluator for `Expr t`. Which errors can it return?
4. Write a type checker: it takes an expression of question 1, and returns either
   an error, or a type `t` with an `Expr t`.
5. In the case of `if`, both branches must have the same type. Which kind of
   equality test do you need, and why isn't `==` enough?
6. Write the function in the other direction, which forgets the types. Prove that
   both evaluators agree on its result.
7. Write a function that simplifies an `Expr t`: `x + 0` becomes `x`, and
   `if true then a else b` becomes `a`. Which mistakes does its type rule out?
   Prove that it doesn't change the value of the expression.

### Problem 6. \* Variables and functions

1. Extend the types of Problem 5 with a function type. A context is a list of
   types, one for each variable that can be used. Define `Var c t`, the positions
   in the context `c` where the type is `t`.
2. Define `Term c t`, the terms of type `t` in a context `c`: variables, integers,
   addition, functions and calls. What is the context of the body of a function?
3. Define environments: one value for each variable of the context. Write the
   function that looks up a variable. Can it fail?
4. Write the evaluator. How do you interpret a function of the language?
5. Write a term that adds one to its argument, and call it on 2.
6. Try to write a term whose evaluation never ends. Lean accepted your evaluator
   without `partial`. What does this say about the programs of this language?

### Problem 7. A state machine

A turnstile is locked or unlocked. A coin unlocks it. Pushing it, when it is
unlocked, lets one person through, and locks it.

1. Define `Path s t`: the sequences of actions that are allowed, and lead from the
   state `s` to the state `t`.
2. Write a sequence that lets two people through. Try to write one where somebody
   pushes a locked turnstile.
3. Write the concatenation of two sequences. What does its type say?
4. Count the coins and the pushes. For a path from locked to locked, what is the
   relation between the two numbers? Prove it. You may have to prove something more
   general.
5. Write a function that takes a list of actions and a starting state, and returns
   the path if the list is allowed.
6. Add a third state, "out of order", which any action can lead to, and which only
   a repair ends. What did you have to change?

### Problem 8. Proofs are values

1. Define `Even n` as a family of propositions, with one constructor for 0 and one
   for `n + 2`. Prove that 4 is even, and that 3 isn't.
2. Prove that the sum of two even numbers is even, with a recursive function.
3. Define `n ≤ m` in the same way. Prove that it is reflexive and transitive.
4. Define the proposition "`x` is an element of the list `xs`". Compare it with the
   type `Var` of Problem 6. When does it matter which proof you have?
5. Define `Sorted xs` for lists of numbers. Write a function that decides it: it
   returns either a proof, or a proof of the contrary.
6. Define `False`, `And`, `Or` and `Exists` as inductive types. Which ones are
   similar to types of data that you know?
7. Define equality yourself: a family with a single constructor. Prove that it is
   symmetric and transitive, and that `a = b` implies `f a = f b`.

### Theory 2

1. In Problem 5, the types of the language are checked by Lean. What did you gain
   compared with the type checker of question 5.4, and what do you still need it
   for?
2. For each of the types `Vect`, `Fin`, `Var`, `Path` and `Even`, forget the
   indices. Which ordinary type is left?
3. An inductive proposition such as `Even`, and a function `Nat → Bool` that
   computes the same thing, are two ways to define the even numbers. Compare what
   each one makes easy.

---

## Part 3. Types described by data

### Problem 9. A small universe

1. Write a function on types with `match`: it returns `true` for `Nat`, and has no
   other case. Predict whether Lean accepts it, and its result on `String`. Read
   the warning.
2. Define a type `Code`, with constructors for numbers, booleans, strings, pairs
   and lists. Pairs and lists contain other codes.
3. Write `asType`, which gives the Lean type for each code.
4. Write a function that prints a value. It takes a code, and a value of the type
   that this code describes.
5. Do the same for equality. Every type described by a code has a `BEq` instance in
   Lean, so why isn't `x == y` accepted directly?
6. Write a function that reads a value from a string, for a given code. Choose your
   own format, and check that it can read what question 4 prints.
7. Write a function that gives a default value, for each code.
8. Add `Option` to the codes. Which functions did Lean ask you to complete?

### Problem 10. Finite types

1. Define codes for the finite types: `Unit`, `Bool`, pairs, and functions from a
   finite type to another. Write `asType`.
2. For each of these types, find the number of values by hand: `Bool → Bool`,
   `Bool × Bool → Bool`, `(Bool → Bool) → Bool`.
3. Write a function that returns the list of all the values of a finite type. Do
   the cases of `Unit`, `Bool` and the pairs first.
4. For the functions, you need the list of all the functions from a finite type to
   the elements of a given list. Write it by recursion on the first type. You can
   see a function from `α × β` as a function that returns a function.
5. \* Finish the case where the argument is itself a function. Hint: if you know
   the result of `f` on each possible argument, you know `f`.
6. Check the numbers of question 2.
7. Write the equality test. Two functions are equal if they agree on every
   argument. Check that applying `not` twice is the identity.
8. How many functions `Bool → Bool → Bool` are associative? How many are
   commutative? Compute it.
9. Add `Empty` and `Option`. Predict the number of functions from `Empty` to
   `Bool`, and from `Bool` to `Empty`. Check.
10. Write a function that prints any value. Print a function as its table.
11. \* Prove that every value of the type is in your list, if functions with equal
    results are considered equal.

### Problem 11. `printf`

1. Define a type `Format`: a sequence of pieces, where each piece is fixed text, a
   place for a string, or a place for an integer.
2. Write a function that takes a format and returns a type. For a place for an
   integer followed by a place for a string, it returns `Int → String → String`.
3. Write `printf`, which takes a format, then its arguments, and returns the
   string. Hint: write a helper with an accumulator.
4. Write a function that reads a format from a string, such as `"%d and %s"`. Call
   `printf` with a format written in this way. What must Lean do to find the type
   of your call?
5. What happens if the format is only known when the program runs? How would you
   still call `printf`?

### Theory 3

1. Compare two ways to write a function that prints values of different types: a
   class, and a universe of codes. In which case can the user add a new type? In
   which case can you write a new function for all the types?
2. In Problem 10, why can you compare functions, when Lean can't do it in general?
3. Add a constructor to the `Code` of Problem 9, such that two different codes describe
   the same Lean type. Find a function of this problem that can now give two different
   results for the same Lean value.

---

## Part 4. A typed database

### Problem 12. Tables

1. Define codes for the types of the columns: integers, strings and booleans. Write
   `asType`, and the instances needed to compare and print the values.
2. A column has a name and a type. A schema is a list of columns. Write `Row`, which
   takes a schema and returns the type of its rows, as nested pairs. For a schema
   with a single column, the row is just the value, without a pair.
3. Define a table with films (title, director, year, length in minutes), and one
   with screenings (title, room, hour). Write four or five rows for each.
4. Write the equality test for rows. If you use the cases `[]` and `c :: cs`, Lean
   refuses. Why? Which cases do you need?
5. Write a second version of `Row`, where the rows always end with `()`. Do
   question 4 again. Which version is simpler to use, and which is simpler to
   define functions for? Choose one for what follows.

### Problem 13. Pointers to columns

1. Define `HasCol s n t`: the proofs that the schema `s` has a column called `n`
   with the type `t`. It must also say where this column is. Which type of
   Problem 6 does it look like?
2. Write by hand the value for the year in the schema of films.
3. Write `get`, which takes a row and such a value, and returns the content of the
   column. What is its result type? Why is there no case for the empty schema?
4. Define `Subschema s s'`: every column of `s` is also in `s'`, and we know where.
5. Write `project`, which keeps only the columns of a smaller schema.
6. Prove that every schema is a subschema of itself. You will need to prove first
   that adding a column to the larger schema changes nothing.
7. Prove that the relation is transitive. What does it say about two projections in
   a row?

### Problem 14. Letting Lean write the pointers

1. Use the tactic `constructor` several times to build a value of type `HasCol`.
   Then use `repeat`.
2. Predict what `by repeat constructor` gives for each of these types, then check:
   `Nat`, `List Nat`, `Vect Nat 4`, a row with a single integer, and
   `HasCol s "price" .int` where `s` has two columns called `price`.
3. For which of these types is the first value that works the one you want? What is
   special about them?
4. Write a macro that searches for a `HasCol`, and another one for a `Subschema`.
   Choose explicitly the order of the constructors.
5. Reverse this order, and use your macros again. Explain what happens.
6. Use a macro on a column that doesn't exist. Read the error as if you didn't know
   how the macro works.

### Problem 15. Queries

1. Define the conditions on the rows of a schema: columns, constants, equality,
   "less than", and "and". Give them a type, as in Problem 5. Write the evaluator.
2. Write the condition "directed by a given person, and longer than 100 minutes".
3. Define `Query s`, the queries whose result has the schema `s`:
   - a table;
   - the union or the difference of two queries;
   - the rows that satisfy a condition;
   - a projection;
   - the product of two queries, if they have no column name in common;
   - a query where one column has another name;
   - a query where a prefix is added to all the names.
4. For each constructor, say which mistakes its type makes impossible.
5. Write the function that runs a query and returns a table. Write one small
   function on tables for each constructor.
6. Write the query "the title, the room and the year of the films shown after
   20:00". Compute the result by hand first.
7. Try to write the product of the two tables without the prefixes. Read the
   error.
8. Among the small functions of question 5, which ones change only the type of a row,
   and not its content?

### Problem 16. Extensions

1. Add dates to the types of columns. Which functions did Lean ask you to complete?
   Which conditions would be useful for dates?
2. Allow empty values in some columns: each column now says whether its values can
   be missing. In SQL, a comparison with a missing value isn't true and isn't
   false. Find the exact rules, and change the types of the conditions.
3. Write a function that optimises a query: two selections in a row become one, and
   a selection on a union is done on both sides. Prove that the result doesn't
   change.
4. \* Take a selection on the product of two tables, where the condition only uses the
   columns of the first table. It is faster to do the selection on the first table, and
   then the product. Write a function that makes this change to a query. How do you
   turn the condition on the product into a condition on the first table?

### Theory 4

1. A `HasCol` is both a proof and a piece of data. Where is it used as a proof?
   Where is it used as data? What would you lose if it were a `Prop`?
2. The schema is known when you write the query. What would you do for a table read
   from a file, whose columns are only known when the program runs?

---

## Part 5. When the types get in the way

### Problem 17. Two additions

1. Define two additions on `Nat`: `plusL`, by recursion on its first argument, and
   `plusR`, by recursion on the second.
2. Predict which of these can be proved with `rfl`, for variables `n` and `k`:
   - `plusL 0 n = n` and `plusL n 0 = n`;
   - `plusL (n + 1) k = plusL n k + 1` and `plusL n (k + 1) = plusL n k + 1`;
   - `plusR n 2 = plusL 2 n` and `plusL n 2 = n + 2`;
   - `plusL 2 3 = plusR 3 2`;
   - `n + 0 = n` and `0 + n = n`.
3. Which of your two functions is Lean's addition closer to?
4. Prove the ones that `rfl` can't prove, by recursion. Use no tactic other than
   `rfl`. You may use `congrArg`.
5. Prove that `plusL n k = plusR n k` for all `n` and `k`.

### Problem 18. Appending two vectors

1. Write `append` for vectors, with the length `plusL n k` in its type.
2. Do it again with `plusR n k`. In each case, write down the type that Lean
   expects, and the type you have. Which equation is missing?
3. Finish it, using the equations of Problem 17 and `▸`.
4. Do it a third time, with the length `k + n` instead of `n + k`. Why is this one
   easy?
5. Come back to question 2.4, and write the version of `drop` that failed.
6. Find a function on vectors for which `plusR` is easier than `plusL`.
7. Write `reverse` with an accumulator, as for lists. What is the type of the
   helper? Which equation do you need?
8. Write in Lean the statement that `append` is associative. Lean refuses the
   statement itself, not the proof. Why? Find two ways to say it anyway, and prove
   one of them.
9. Put `plusL` in another file that starts with `module`, and import it. Does the
   first version still compile? Which information does it need about `plusL`?

### Problem 19. The other way

1. Define `Vector' α n` as the lists whose length is `n`: a subtype.
2. Write `map`, `zipWith`, `append`, `reverse`, `take` and `drop` for this type,
   with the functions on lists. Where are the proofs now?
3. Prove that `append` is associative, in the sense of question 18.8. Compare.
4. Write the conversions between this type and `Vect`. Prove that they are
   inverses.
5. Compare the two definitions: what is automatic, what must be proved, and what
   happens if you change the way a function is written?

### Problem 20. Parameters and indices

1. For each of these types, predict which arguments are parameters and which are
   indices, and check with `#print`: `List`, `Vect`, your `Fin`, Lean's `Eq`,
   and `HasCol`.
2. Change the order of the arguments of `HasCol`, to get as many parameters as
   possible.
3. Predict which of these inductive types Lean accepts, then check:
   - `T (α : Type) : Type`, with a constructor `T (α × α) → T α`;
   - `T : Type → Type`, with the same constructor;
   - `T : Type → Type 1`, with the same constructor;
   - `T (n : Nat) : Type`, with a constructor `T 3`.
4. Write a type where an argument is after the colon, and yet `#print` counts it as
   a parameter.
5. State the rules you found, for the order of the arguments and for the universes.

### Theory 5

1. Two expressions can be equal by definition, or because of a proof. Who checks
   each one, and when? Give an example of an equation that is true, but not by
   definition.
2. Usually, you can replace a function by another one that returns the same
   results, and nothing else changes. When is this false in Lean?
3. You have a proof of `n = k` and a `Vect α n`. Why isn't it already a
   `Vect α k`?
4. When would you choose an indexed family, and when would you choose an ordinary
   type with a proof next to it? Find an example of each, in this sheet.

---

## Part 6. Beyond the book

### Problem 21. A correct compiler

1. Define a stack that contains integers and booleans, where the types of the
   elements are known: `Stack ts`, for a list of types `ts`.
2. Define the instructions of a machine that works on this stack: push a value, add
   the two integers on top, compare them, and choose between two pieces of code
   according to the boolean on top. `Code s t` is a program that turns a stack of
   type `s` into a stack of type `t`.
3. Write the function that runs a program. Which errors can happen?
4. Write a compiler from the expressions of Problem 5 to this machine. What does its
   type say about the stack at the end?
5. Write a wrong compiler with the same type.
6. State and prove that yours is correct: running the compiled expression puts its
   value on the stack. If the induction doesn't work, make the statement more
   general.

### Problem 22. A correct sort

1. Write insertion sort for lists of numbers, with a type that says that the result
   is sorted.
2. Find a wrong function with this type.
3. Define "the list `xs` is a permutation of the list `ys`", and add it to the type.
   Finish the function.
4. Write it again as an ordinary function on lists, followed by two theorems.
   Compare the two styles.

### Problem 23. Programs with a state in their type

1. Take the turnstile of Problem 7. Define `Program s t α`: a program that starts
   in the state `s`, ends in the state `t`, and returns an `α`. It can also ask how
   many people have gone through.
2. Write `pure` and `bind`. What happens to the states in the type of `bind`?
3. State the three laws, and prove them.
4. Why can't you use Lean's `Monad` class?
5. An action can now fail: inserting a coin only works half the time. How do you say
   that the new state depends on the result?
6. Which real programs have rules like this one? Think of files, connections and
   locks.

### Problem 24. Data and proofs about functions

1. Define a type for the functions `Bool → Bool`, as a table. Convert in both
   directions, and prove that the conversions are inverses. Where do you need
   `funext`?
2. Generalise it: for any `n`, convert between `Fin n → α` and `Vect α n`. You
   already did it. Where?
3. Generalise again, to the binary trees of Problem 4: which functions are they the
   tables of?
4. Try to define a type of tables for the functions `Nat → α`, as an inductive type
   whose constructors don't contain any function. Why is it impossible?

### Theory 6

1. A function that returns a proof of its own correctness, and a function followed
   by a theorem: compare them for the author, for the user, and for someone who has
   to change the function later.
2. A type can be so precise that a single function has it. Find an example in this
   sheet. What is left to test?
3. Look at your own `ed`. Find one mistake that a dependent type could prevent.
   Would it be worth it?

---

## To finish

1. Without looking, define `Vect`, `Fin` and equality.
2. For each family you defined, say in one sentence which mistakes it prevents, and
   what it costs.
3. Explain to someone who knows C, but not Lean, what `printf` does in Problem 11.
