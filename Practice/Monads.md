# Monads, as exercises

Parts 1 to 6 follow chapter 4 of *Functional Programming in Lean*:
<https://lean-lang.org/functional_programming_in_lean/Monads/>.
Part 7 and the theory sections go further.

- Work in your own namespace, and write your own version of every type and class
  named here, `Option` included. Only the basic types are Lean's: numbers,
  strings, booleans, lists, pairs, `⊕`, `Unit` and `Empty`.
- Don't use `deriving`. When you need to compare or print the values of a type you
  defined, write the `BEq`, `Repr` or `ToString` instance yourself.
- `xs[i]?` and `List.lookup` return Lean's `Option`, so you need your own versions
  of these too.
- "Prove" means in Lean if you can, on paper otherwise.
- "Predict" means write down your answer before running the code.
- Questions marked \* are harder, and can be skipped.

---

## Part 1. Four examples

Each problem starts with a long version, written by hand. You then find the
repeated part and move it into a function. That function will turn out to be
`bind` for the type at hand.

### Problem 1. `Option`

0. Define `Option α`, and a function that looks up an index in a list and returns
   your `Option`. Write the instances you need to test it with `==` and `#eval`.
   What do they require of `α`?
1. Write a function that returns the 1st, 3rd, 5th and 7th elements of a list as
   a tuple in an `Option`. Return `none` if any of them is missing. Use only
   `match`.
2. The same piece of logic is repeated for each lookup. Describe it in one
   sentence.
3. Write `andThen`, a function that contains this logic once. It takes an
   `Option α` and a function that says what to do with the `α`.
4. Rewrite the function of question 1 with `andThen`.
5. Declare an infix operator for `andThen`, and rewrite the function with it. The
   chain should need no parentheses.
6. Write a function `follow` that takes a `List Nat` and does four lookups in it.
   The first lookup is at index 0. Each of the others is at the index that the
   previous lookup returned. Return the result of the last one, or `none` if a
   lookup fails. Use your operator.

   For example, with `[2, 0, 3, 1]`:
   - index 0 contains 2;
   - index 2 contains 3;
   - index 3 contains 1;
   - index 1 contains 0, so the result is 0.
7. If you used `λ` in `follow`, write it again without any.
8. If you declared your operator with `infixl`, change it to `infixr`, or the
   opposite. Does `follow` still compile? Does the function of question 5? Explain
   the difference.

### Problem 2. `Except`

1. Define `Except ε α`: either an error of type `ε`, or a result of type `α`.
2. Write a lookup in a list that returns an `Except String`. The error message
   gives the index that was requested and the largest valid index. Check that
   the message makes sense for an empty list.
3. Write the function of question 1.1 again with this lookup, using only `match`.
4. Write `andThen` for `Except`, and use it to shorten question 3.
5. Compare `andThen` for `Option` and for `Except`. What is the only difference?
6. If the 3rd and the 5th elements are both missing, which error is returned?
   Which part of `andThen` is responsible?

### Problem 3. `WithLog`

1. Write a function that goes through a list of integers once, and returns both
   their sum and the list of the even ones, in order. Return a pair.
2. Write a function that goes through a binary tree of integers (left subtree,
   node, right subtree), and returns both the sum and the list of visited nodes.
3. Define `WithLog ω α`, a structure with a list of logged items of type `ω` and
   a result of type `α`.
4. Write `andThen` for `WithLog`. The final log contains the items of the first
   computation, then those of the second.
5. Write `save`, which logs one item. What result type should it have?
6. Write `ok`, which returns a given value and logs nothing.
7. Rewrite questions 1 and 2 with `andThen`, `save` and `ok`.
8. Change the tree function so that it visits the right subtree first. Do it for
   both versions, and compare the amount of work.
9. Write `step`, which takes a natural number `n`, logs it, and returns `n / 2` if
   `n` is even, or `3 × n + 1` if it is odd. Then write a function that takes a
   number and applies `step` to it three times in a row, with `andThen`.

   For example, starting from 6:
   - the first step logs 6 and returns 3;
   - the second logs 3 and returns 10;
   - the third logs 10 and returns 5, so the result is 5 and the log is 6, 3, 10.
10. In question 7, no step uses the result of an earlier step to choose what to log.
    Is this also true in question 9?

### Problem 4. `State`

A ticket machine gives the numbers 5, 6, 7… one at a time. In C, it would be a
global counter. Here, the counter has to be passed around.

**By hand.** There is no monad in this part.

1. Write `ticket`. It takes the next free number, and returns a pair: the number you
   get, and the new next free number. From 5, it returns `(5, 6)`.
2. Write `threeTickets`. It takes the next free number, calls `ticket` three times,
   and returns the three numbers, and the new next free number. From 5, it returns
   `((5, 6, 7), 8)`. Don't use `+`: only `ticket` can count.
3. In `threeTickets`, give the third call the same number as the second one. Does it
   still compile? What does it return?

**With `andThen`.** The goal is to never write the intermediate counters again.

4. `ticket` and `threeTickets` both have a type of the form
   `Nat → (something × Nat)`. Define `State σ α`, the type `σ → α × σ`. It is a
   function that is waiting for a counter. Write the type of `ticket` with it.
5. Write `ok`, which takes a value and returns a `State σ α`. It gives this value
   back, and doesn't change the counter.
6. Write `andThen`. It takes a `State σ α` and a function `α → State σ β`, and
   returns a `State σ β`. This result is a function too, so start by taking a
   counter. Then there are two things to run, one after the other. Which counter
   does each one receive?
7. Write a program that takes one ticket and returns it multiplied by 10, with
   `ticket`, `andThen` and `ok`. From 5, it returns `(50, 6)`.
8. Rewrite `threeTickets` with `ticket`, `andThen` and `ok`. Can you still make the
   mistake of question 3?

**Any state.** `ticket` is only one way to use the counter.

9. Write `get`. It returns the current state as its result, and doesn't change it.
10. Write `set`. It takes a new state, and replaces the current one with it. What
    result does it return?
11. Rewrite `ticket` with `get`, `set`, `andThen` and `ok`.

**Numbering.** Use `ticket`, `andThen` and `ok`. You shouldn't see any counter.

12. Number the elements of a list. From 5, `[a, b, c]` becomes
    `[(5, a), (6, b), (7, c)]`, and the next free number is 8.
13. Number the nodes of a binary tree. A node takes its ticket first, then you number
    its left subtree, then its right subtree. The result is a tree of the same
    shape. From 0:

    ```
          a                 a0
         / \               /  \
        b   c     →      b1    c3
       /                /
      d                d2
    ```
14. Change the order: the left subtree first, then the node, then the right subtree.
    Which lines did you have to move? From 0, the same tree becomes:

    ```
          a2
         /  \
       b1    c3
      /
    d0
    ```
15. \* Write question 14 again by hand, without `State`. Compare the two versions.

### Problem 5. Comparison

1. Write the types of the four `andThen` functions one above the other. Find the
   general form they share.
2. Do the same with `ok`. For `Option` and `Except`, which function plays that
   role?
3. For each of the four types, list the other operations (such as `save` or
   `get`). What can they do that `ok` and `andThen` can't?

---

## Part 2. The `Monad` class

### Problem 6. Instances

1. Define a class `Monad` with two operations: `pure`, the general form of `ok`,
   and `bind`, the general form of `andThen`. What is the type of its parameter?
2. Write the instances for `Option`, `Except ε`, `WithLog ω` and `State σ`.
3. Can a program in `State σ` start with a state of type `Nat`, and finish with a
   state of type `String`? Explain with the type of `bind`.
4. Write the function of question 1.1 once, for any monad `m`. Add an argument to
   it: the lookup function to use, which returns an `m α`. Test it with the lookups
   of Problems 1 and 2. Why can't it work without this argument?
5. Write `mapM` for lists: it applies a function `α → m β` to each element, from
   left to right, and returns an `m (List β)`.
6. Use `mapM` with `State` to turn 1, 2, 3, 4, 5 into 0, 1, 3, 6, 10 (the sum of
   the elements before each one). Starting from 0, the final state should be 15.
7. Use `mapM` with `WithLog` to log the even elements of a list, and return the
   list unchanged.
8. Write `mapM` for binary trees, visiting each node before its two subtrees.
   Test the order with `WithLog`.

### Problem 7. The identity monad

1. Define your own `Id α`, which is just `α`, and write its `Monad` instance.
2. What does `mapM` do when used with `Id`?
3. Use `mapM` with `Id` to add 1 to each element of a list. If you pass
   `λ n => n + 1`, Lean gives an error. Explain it, then tell Lean which monad to
   use.

### Problem 8. The monad laws

1. Write the three laws in Lean, for any monad:
   - left identity: `pure v`, then `f`, is the same as `f v`;
   - right identity: `m`, then `pure`, is the same as `m`;
   - associativity: `m`, then `f`, then `g`, can be grouped either way.
2. Prove them for `Option`, `Except ε`, `WithLog ω`, `State σ` and `Id`.
3. Each of the following replaces `bind` by a wrong version. The types are still
   correct. For each one, say which of the three laws hold. Prove those, and give
   a counterexample for the others.
   - `Option`: `bind` always returns `none`.
   - `WithLog`: `bind` puts the second log before the first.
   - `State`: `bind` gives the second computation the initial state, instead of
     the state left by the first.
4. One of the three wrong versions satisfies all the laws. Run the same program with
   it and with the normal version. What is different in the result?
5. \* Generalise `WithLog`: the log is no longer a list, but a value of any type `ω`.
   You have an operation `ω → ω → ω`, used instead of the concatenation, and an
   element of `ω`, used instead of the empty list. What must be true about them for
   the three laws to hold?

### Theory 1

1. Define `map` using only `pure` and `bind`. Prove `map id = id` and
   `map (g ∘ f) = map g ∘ map f` from the three laws. Say which laws you used.
2. For which of the five monads can you write a function `m α → α`, for every
   `α`? For the others, say what goes wrong, or which extra argument would make
   it possible.
3. Take two computations that don't depend on each other. For which of the five
   monads can you always run them in the other order, and get the same result?
4. How many different values of type `State Bool Bool` are there? How many of them
   never change the state?
5. The second argument of `bind` is a function `α → m β`. Suppose it were just an
   `m β`. Give an example of a program you couldn't write any more.
6. "A monad is a container." For which of the five monads is this a good
   description? For which is it misleading?

---

## Part 3. Arithmetic expressions

### Problem 9. An evaluator

1. Define a type of arithmetic expressions. An expression is an integer constant,
   or a binary operator applied to two expressions. The type of operators is a
   parameter.
2. Define a type with four operators: plus, minus, times, div. Write the
   expression 14 / (45 − 5 × 9).
3. What does Lean return for 14 / 0 in `Int`?
4. Write an evaluator that returns an `Option Int`, with `none` for a division by
   zero. Use a separate function to apply an operator to two integers.
5. Write a second evaluator that returns an `Except String Int`. The error message
   gives the number that was being divided. What did you have to change?
6. Replace both evaluators by a single one that works for any monad, and takes as
   an argument the function that applies an operator.
7. The two functions you pass to it are still almost identical. Change the
   evaluator so that you only pass the function that does the division.

### Problem 10. Special operators

1. Define a type of operators with plus, minus, times, and a fourth case that
   holds a "special" operator. The type of special operators is a parameter.
2. Adapt the evaluator. It now takes, as an argument, the function that applies a
   special operator to two integers and returns an `m Int`.
3. Get back the two evaluators of Problem 9, with division as the only special
   operator.
4. Evaluate expressions with no special operator at all. Use `Empty` as the type
   of special operators, and write the function that applies them, for any monad.
5. Use it with `Id` to evaluate 5 + (−14).

### Problem 11. `Many`

We add a special operator `choose`: `choose(x, y)` can be `x` or `y`. An
expression now has several possible results. A division by zero gives no result.

1. Find by hand all the results of these expressions:
   - 1 + choose(2, 5)
   - 1 + 2 / 0
   - 90 / (choose(−5, 5) + 5)
   - choose(1, 2) − choose(1, 2), where the two choices are independent
2. Define `Many α`. It is like a list, except that the tail is a function from
   `Unit`, so that it is only computed when needed.
3. Write the following functions:
   - `one`, with a single result;
   - `union`, with the results of the first, then those of the second;
   - `fromList`;
   - `take n`, which returns the first `n` results as a list;
   - `takeAll`.
4. Write the `Monad` instance. `bind` applies the function to each result, and
   puts together everything it returns.
5. Write the function that applies the special operators `div` and `choose`. Use
   it with your evaluator to check question 1.
6. Can a value of type `Many α` have infinitely many results? Explain.
7. \* Prove the three laws. You will need a few lemmas about `union`.

### Problem 12. Search with `Many`

1. Write a function that takes a goal and a list of natural numbers, and returns
   a `Many` with every way to pick some of the numbers so that their sum is the
   goal. Each number in the list can be used once.
2. Check it: there are 20 ways to reach 15 with the numbers 1 to 10, and 3 ways to
   reach 5 with the numbers 1 to 5.
3. Take a list with the number 1 repeated twenty times, and the goal 10. Measure
   the time needed to get only the first result, then to get all of them.
4. The first result should be much faster to get. If it isn't, find which
   function computes too much, and explain why.
5. Fix it, and measure again.

### Problem 13. `Reader`

Special operators are now strings. The user provides an environment: a list that
associates names with functions `Int → Int → Int`.

1. One solution is to add the environment as an argument of the evaluator. What
   would you have to change in the evaluator?
2. Define `Reader ρ α`, the type of functions from an environment `ρ` to a result
   `α`.
3. Write its `Monad` instance.
4. Write `read`, which returns the environment.
5. Write the function that applies a special operator: it looks up the name in the
   environment, and returns 0 if it isn't there.
6. Without changing the evaluator, compute max(5 + 4, mod(17, 10)), in an
   environment that contains `max` and `mod`. Then remove `mod` from the
   environment, and predict the result.
7. Prove the three laws.
8. Write a function `toState` that turns a `Reader ρ α` into a `State ρ α`. Prove
   that `toState (pure x)` is `pure x`, and that `toState (bind m f)` is the `bind`
   of `toState m` and `λ x => toState (f x)`.

### Problem 14. Combining two effects

1. Define `ReaderOption ρ α` as `ρ → Option α`, and `ReaderExcept ε ρ α` as
   `ρ → Except ε α`. Write their `Monad` instances and prove the laws.
2. Use `ReaderExcept` with an evaluator where a special operator is either a
   division or a name. The two possible errors, unknown name and division by
   zero, must have different messages.
3. Now combine `State` and `Option`. There are two possible types: one where a
   failure loses the state, and one where a failure keeps it. Define both.
4. Write both `Monad` instances.
5. Write a program that changes the state and then fails. Run it with both types,
   and compare.
6. For each of the two types, give an example of a real program where it is the
   right choice.

### Problem 15. Tracing

1. Define a type of special operators with three cases: traced plus, traced minus and
   traced times. They compute the same results as the ordinary operators.
2. Write the function that applies it. It returns a `WithLog`, where the log
   contains the operator and its two arguments.
3. Evaluate (1 + 2) × (3 − 4) with all three operators traced. Predict the log and
   its order. The result should be −3.
4. Change the evaluator so that it evaluates the right argument before the left one.
   Predict the new log.

### Theory 2

1. Take an expression with no special operator. Prove that your evaluator returns
   `pure` of some integer, in any monad that satisfies the laws.
2. A function has the type `List α → m (List α)`, for any `α` and any monad `m`,
   and takes no other argument. Can it return `none` when `m` is `Option`?
   Explain.
3. A function `α → Many β` can be seen as a relation between `α` and `β`. In terms
   of relations, what is `pure`? What do you get by chaining two such functions
   with `bind`?
4. Suppose `m` and `n` are monads. Try to write a `Monad` instance for `m (n α)`,
   without knowing anything else about them. Which step is impossible?

---

## Part 4. `do` notation

`do` only works with Lean's own `Monad` class. From here on, give your types
instances of that class.

### Problem 16. What `do` means

1. Rewrite each of these `do` blocks with `bind` and `pure`, or with an ordinary
   `let`:
   - a block that contains a single expression;
   - a block that starts with `let x ← e`;
   - a block that starts with an expression `e`, whose result isn't used;
   - a block that starts with `let x := e`.
2. In the third case, what must the result type of `e` be? Try another type.
3. Rewrite the tree numbering, `mapM` and the evaluator with `do`.
4. Write the three laws using `do` blocks instead of `bind`.

### Problem 17. Nested actions

Inside a `do` block, `(← e)` can be used in the middle of an expression.

1. Rewrite the function of question 6.4 and the evaluator with nested actions.
2. Do the same with the tree numbering. In which order are the three actions run?
   Check with `WithLog`.
3. In `IO`, write the expression `false && (← e)`, where `e` prints a message and
   returns `true`. Predict whether the message is printed. Run it and explain.
4. Try to use a nested action inside each branch of an `if` expression written on
   the right of a `let x :=`. Read the error message. Which problem is Lean
   avoiding?

---

## Part 5. `IO`

### Problem 18. The definition of `IO`

1. Use `#print` on `IO`, then on the name you find in its definition, and so on,
   until you reach a type that isn't defined from another monad.
2. Compare this type with those of question 14.3. Which one is it? Why is the
   other one unsuitable for `IO`?
3. Write down what you think its `pure` and its `bind` are. Then print them and
   compare.
4. The state in `IO` represents the outside world, but contains no data. What is
   it used for?

### Theory 3

1. Compare these two programs: one runs the same "read a line" action twice; the
   other runs it once, and uses its result twice. Explain why this doesn't
   contradict the fact that Lean is a pure language.
2. In a `do` block, write `let x := IO.println "hello"`, and never use `x`. What
   is printed? Explain.
3. Suppose there were an ordinary function `IO α → α` that runs an action and
   returns its result. Give an example of two expressions that should be equal,
   and wouldn't be any more.

---

## Part 6. Small conveniences

### Problem 19. Several patterns, one result

In a `match`, several patterns can share the same right-hand side.

1. Write a function `α ⊕ α → α` that returns the value it is given, with a single
   right-hand side.
2. Write a function `Nat ⊕ Bool → String` that prints the value, with a single
   right-hand side. The variable has a different type in each pattern. Why does
   Lean accept this?
3. This question is about a trap.
   - Define a constant `str : String`, outside of any function.
   - Write a function from `(Nat × String) ⊕ (Nat × Nat)` to `String`, with two
     patterns that share one right-hand side: `str`.
   - In the first pattern, call the string `str`. In the second, don't use this name.
   - Predict what the function returns for a value of each side.

---

## Part 7. Beyond the book

### Problem 20. `join` and composition

1. Write `join`, of type `m (m α) → m α`, using `bind`.
2. Say in one sentence what `join` does for each of the monads you know.
3. Write `bind` using only `join` and `map`.
4. Define the composition of `f : α → m β` and `g : β → m γ`. Its type is
   `α → m γ`.
5. Rewrite the three laws using this composition and `pure`. Which familiar
   structure do you recognise?
6. Rewrite the three laws using `join`, `map` and `pure`.

### Problem 21. Collecting every error

1. Write a function that takes an `Except (List String) α` and an
   `Except (List String) β`, and returns an `Except (List String) (α × β)`. If
   both have errors, return all of them.
2. Use it to validate a form with a name, an age and an email. Every mistake must
   be reported.
3. Write a function that applies `α → Except (List String) β` to every element of
   a list, and reports the errors of all the elements.
4. Write a function with the same type as the one of question 1, but define it with
   the `bind` of `Except`. Give two errors to both functions, and compare.
5. \* Suppose that you replace the `bind` of question 4 by another function with the
   same type. Prove that the result still can't contain both errors. Hint: consider
   the case where `α` is `Empty`.
6. What can you do with `bind` that you can't do with the function of question 1?

### Problem 22. Probabilities

1. Define `Dist α`, a list of values, each with a rational probability.
2. Write its `Monad` instance. What does `bind` do with the probabilities?
3. Write a function that gives the same probability to each element of a list,
   and one that computes the probability of a condition.
4. Compute the probability that the sum of two dice is 7. You should find 1/6.
5. Monty Hall: a car is behind one of three doors. You choose a door. The host
   knows where the car is, and opens another door, without the car. You can then
   keep your door or switch. Compute the probability of winning in both cases.
   You should find 1/3 and 2/3.
6. Now the host doesn't know where the car is, and opens one of the two other
   doors at random. Compute the probability that switching wins, given that the
   car wasn't behind the opened door. Predict it first.

### Problem 23. Continuations

1. Define `Cont ρ α` as `(α → ρ) → ρ`. The function `α → ρ` represents the rest of
   the program, and is called a continuation.
2. Write its `Monad` instance, and prove the three laws.
3. Use it with the evaluator of Problem 10. For a division by zero, ignore the
   continuation and return an error directly. Which type `ρ` did you choose?
4. Write the special operator `choose` with `Cont`, by calling the continuation
   twice. Which type `ρ` do you need this time?
5. For any monad `m`, write a function `m α → Cont (m β) α`, and a function
   `Cont (m α) α → m α`.
6. Which feature of ordinary programming languages is question 3 similar to?

### Problem 24. Programs as data

Here, a program doesn't perform its effects. It is a value that describes them,
and other functions run it.

1. Define a type `Request` with two cases: ask for a line of text, and print a
   string.
2. Define a function from `Request` to `Type` that gives the type of the answer to
   each request.
3. Define `Program α`. A program is either finished, with a result of type `α`, or
   it is a request, with a function that takes the answer and returns the rest of
   the program.
4. Write its `Monad` instance, and prove the three laws. Why do you need
   induction here, but not for `State`?
5. Write a program that asks for two names, and prints a greeting with both.
6. Write a function that runs a program in `IO`.
7. Write a function that runs a program without `IO`. It takes the list of answers
   to give, and returns the list of printed strings. Decide what to do if there
   aren't enough answers.
8. Use question 7 to prove that your program is correct: for any two names, if they
   are the answers, then the list of printed strings is the one you expect.

### Problem 25. \* A parser

1. Define `Parser α`: a function that takes the remaining characters, and either
   fails or returns a result with the characters that are left. Which type of
   question 14.3 is this?
2. Write its `Monad` instance.
3. Write a parser that reads one character satisfying a condition.
4. Write a function that tries a parser and, if it fails, tries another one from
   the same position.
5. Write a function that applies a parser as many times as possible, and returns
   the list of results. How do you make sure it terminates?
6. Write a parser for integers, then for the expressions of Problem 9, with
   parentheses and the usual priorities. Check that 10 − 3 − 2 gives 5, not 9.
7. Parse an expression, then evaluate it with `Option`, `Except` and `WithLog`.
8. Write a function that prints an expression. If you print an expression and
   parse the result, do you always get the same expression? If you parse a text
   and print the result, do you always get the same text?

### Theory 4

1. `Except (List String)` has a `Monad` instance, but the function of question
   21.1 doesn't come from it. Compare what the two let you do.
2. Find a type constructor that has a `map` satisfying its two laws, but for
   which you can't write `pure`.
3. The laws of `Cont` were very easy to prove. Compare them with the laws of
   function composition.
4. "Monads are how pure languages do side effects." Find a monad in this sheet
   that has nothing to do with side effects. How would you correct the sentence?

---

## To finish

1. Write down, from memory, the two operations of a monad and the three laws.
2. For each monad you defined, say in one sentence what its programs can do.
3. Choose a feature of a language you know that isn't covered here. Try to write a
   monad for it, and check the laws.
