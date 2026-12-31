# Monad transformers, as exercises

Parts 1 to 5 follow chapter 6 of *Functional Programming in Lean*:
<https://lean-lang.org/functional_programming_in_lean/Monad-Transformers/>.
Part 6 and the theory sections go further.

- Work in your own namespace, and write your own version of every type,
  transformer and class named here.
- There is one exception: `Functor`, `Applicative`, `Monad` and `Alternative` are
  Lean's, because `do` only works with them. `IO` is Lean's too.
- Some notations need other classes of Lean. A question then tells you to switch
  from your class to Lean's.
- Don't use `deriving`. When you need to compare or print the values of a type you
  defined, write the `BEq`, `Repr` or `ToString` instance yourself.
- "Prove" means in Lean if you can, on paper otherwise.
- "Predict" means write down your answer before running the code.
- Questions marked \* are harder, and can be skipped.

---

## Part 1. Adding a configuration to `IO`

### Problem 1. Printing a directory

The goal is a program that prints the content of a directory and of its
subdirectories, with indentation, like the command `tree`.

1. Write a first version. It takes a path and the current depth. Sort the entries
   by name, so that the output is always the same. Lean won't accept it as an
   ordinary recursive function. Why, and what do you do about it?
2. Define a configuration, with two options: use only ASCII characters to draw the
   tree, and show the entries whose name starts with a dot. Pass it as an argument.
3. Each line starts with the characters that draw the indentation. Store them as a
   string in the configuration, and remove the argument for the depth. When does this
   string change?
4. Read the options from the command line, along with an optional starting
   directory. If an argument isn't valid, print a help message on the error output,
   and exit with code 1.
5. Count the functions that take the configuration only to give it to another
   function.
6. Suppose that you pass the old configuration to a recursive call, instead of the
   new one. Does the program still typecheck? What does it print?

### Problem 2. A monad for this program

1. Define `ConfigIO α`: a function from a configuration to an `IO α`. Write its
   `Monad` instance. Compare with `Reader` in the sheet on monads.
2. Write `currentConfig`, which returns the configuration.
3. Write `runIO`, which turns an `IO α` into a `ConfigIO α`.
4. Write `locally`, which runs an action with a modified configuration. What is the
   configuration after this action?
5. Rewrite the program with these functions. No function should take the
   configuration as an argument any more.
6. Can you still make the mistake of question 1.6?
7. Add an option that limits the depth. List the functions you had to change. Which
   ones would you have changed in Problem 1?

### Problem 3. `ReaderT`

1. In `ConfigIO`, replace the configuration by any type `ρ`, and `IO` by any monad
   `m`. Call the result `ReaderT ρ m α`.
2. Write its `Monad` instance. Which properties of `m` do you need to prove the
   three laws? Prove them.
3. Which types of the sheet on monads are `ReaderT ρ Id` and `ReaderT ρ Option`?
4. Define a class `MonadLift m n`, with a function `m α → n α` for every `α`. Write
   the instance from `m` to `ReaderT ρ m`. Which function of Problem 2 is it?
5. A lift must be compatible with `pure` and `bind`. State these two laws, and
   prove them for `ReaderT`.
6. Rewrite the program of Problem 1 with `ReaderT`.
7. Switch to Lean's `MonadLift`, and remove all the explicit lifts. How does Lean
   know where to put them?

### Problem 4. A class for `read`

1. Define a class `MonadReader ρ m`, with an operation `read` that returns a value
   of type `ρ`. Write the instance for `ReaderT`.
2. In a program in `ReaderT`, get an option directly with `(← read).showHidden`, or
   whatever you called this field. Lean refuses. What doesn't it know?
3. Mark `ρ` as an `outParam`, and try again. What did you tell Lean?
4. With this change, what can't you do any more with a monad that contains two
   configurations?
5. Define a second class for `locally`, and write its instance. The usual name of
   this operation is `withReader`.
6. Write the functions that print a name so that they work in any monad that has a
   configuration and can run `IO` actions. Which instances do they need?

### Theory 1

1. A transformer takes a monad and returns a monad. What is the type of `ReaderT`
   itself?
2. Is there a function in the other direction, from `ReaderT ρ m α` to `m α`, for
   every `m`? What does it need?
3. With `ReaderT`, the configuration doesn't appear in the calls any more. What do
   you gain, and what do you lose, compared with an explicit argument? For which
   size of program does it become worth it?

---

## Part 2. A collection of transformers

Every problem of this part has the same steps:

- define the type;
- write its `Monad` instance;
- prove the three laws, assuming that `m` satisfies them;
- write the lift from `m`, and prove its two laws;
- define a class for the new operations, and write the instance.

### Problem 5. `OptionT`

1. There are two ways to combine `Option` with a monad `m`: `m (Option α)` and
   `Option (m α)`. Describe an action of each type when `m` is `IO`. For which one
   can you write `bind`?
2. Define `OptionT m α` and try to write its `Monad` instance directly. Read the
   error. Which instance of `pure` does Lean choose, and why?
3. Write two functions, `mk` and `run`, that do nothing except change the type.
   Write the instance again with them.
4. Do the steps given above. For the new operations, use `Alternative`: `failure`
   and `orElse`.
5. Write a program that asks for a first name, then for a city, and prints both. An
   empty answer is a failure. Predict what happens if the first answer is empty.
6. Change it so that an empty city is replaced by a default value.
7. In `OptionT IO`, write an action that prints a message and then fails. Use it as the
   first argument of `orElse`. Is the message printed? Do the same with an action that
   creates a file. Does the file still exist at the end?

### Problem 6. `ExceptT`

1. Define `ExceptT ε m α`, and do the steps given above.
2. An action of type `Except ε α` can also be turned into an `ExceptT ε m α`. Write
   this second lift.
3. Define a class `MonadExcept ε m` with two operations: `throw`, and `tryCatch`,
   which takes an action and a function that handles the error. Choose their types.
   Why can `throw` return an `m α` for every `α`?
4. Write a program that reads a text where each line contains a name, `=` and an
   integer. It returns the list of pairs. The three possible errors are: no `=`, an
   empty name, and a value that isn't an integer. Give the line number in the error.
5. Write it for any monad that has an instance of `MonadExcept`. Use it with
   `Except`, then with `ExceptT` and `IO`, where the text comes from a file.
6. Switch to Lean's `MonadExcept`, and use `try … catch`. Write a function that
   replaces a value that isn't an integer by 0, and lets the other errors through.
7. Write the instance of `MonadExcept` for `Option`. What is `ε`?

### Problem 7. `StateT`

1. Define `StateT σ m α`, and do the steps given above. The class `MonadState σ m`
   has the operations `get` and `set`.
2. Write `modify`, which applies a function to the state.
3. Write `modifyGet`, which applies a function `σ → α × σ`: it changes the state
   and returns a result. Lean puts it in the class, although it can be written with
   `get` and `set`. The reason is speed: look at how many references to the state
   exist at the same time in each version.
4. Write a program that reads a string and checks that its parentheses match. The
   state contains the number of open parentheses, and the largest number reached
   so far. The error gives the position of the first problem.
5. Add a `StateT` to the program of Problem 1, to count the files and the
   directories. Print the two numbers at the end. Which functions did you change?
6. You could also count them without a state, if each function returned its count.
   Compare the two versions.

### Problem 8. `WriterT`

1. Define `WriterT ω m α`, the transformer version of `WithLog`, and do the steps
   given above. The class `MonadLog ω m` has a single operation, `log`.
2. Which type of the sheet on monads is `WriterT ω Id`?
3. Write the instances of `MonadLog` for `ReaderT ρ m`, `ExceptT ε m` and
   `StateT σ m`, when `m` has one.
4. Write an instance of `MonadLog String IO` that prints each message immediately.
5. Take the evaluator of the sheet on monads, and make it log each operation and
   throw an error for a division by zero. Write it for any monad that has the two
   classes.
6. Run it with the messages printed in `IO`, then with a pure monad.

### Problem 9. Unfolding

1. Write each of these types as an ordinary type, without any transformer:
   - `StateT σ (Except ε) α`;
   - `ExceptT ε (StateT σ Id) α`;
   - `ReaderT ρ (StateT σ (ExceptT ε IO)) α`;
   - `OptionT (WriterT ω (StateT σ Id)) α`.
2. In the other direction, find a stack of transformers for each of these:
   - `σ → List (α × σ)`;
   - `ρ → σ → Except ε (α × σ)`;
   - `σ → Except ε α × List ω × σ`, up to the order of the pairs.
3. Which of the types of question 1 lose the state when there is an error?

---

## Part 3. The order of transformers

### Problem 10. A bank account

The state is the balance of an account. A program is a list of operations:
deposit n, or withdraw n. Withdrawing more than the balance is an error.

1. Write a function that runs a list of operations, for any monad that has a state
   and exceptions.
2. Write a second one that runs a list of operations and, if there is an error,
   catches it and withdraws a fee of 1.
3. Run it from a balance of 10, on "deposit 5, withdraw 20", with
   `StateT Nat (Except String)`, then with `ExceptT String (StateT Nat Id)`.
   Predict both final balances. You should find 9 and 14, in some order.
4. Explain the difference using the two types, unfolded as in Problem 9.
5. Which of the two behaves like exceptions in C++ or Java? Which one would a bank
   want?
6. Take the stack that keeps the state after an error. Write `transaction`: it runs an
   action, and restores the initial state if the action fails. Now take the other
   stack: can you write an action that fails, and still keeps the operations made
   before the error?

### Problem 11. Which transformers commute?

Two transformers commute if exchanging them gives essentially the same monad: there
is a conversion in both directions, and it is compatible with `pure` and `bind`.

1. For each pair, unfold the two types with `Id` at the bottom, and say whether they
   commute:
   - `ReaderT` and `StateT`;
   - `ReaderT` and `ExceptT`;
   - `StateT` and another `StateT`;
   - `StateT` and `WriterT`;
   - `WriterT` and `ExceptT`;
   - `StateT` and `ExceptT`.
2. Prove it for one pair that commutes.
3. For each pair that doesn't, write a program that gives different results.
4. Does `ReaderT` commute with every transformer of this sheet? Explain.

### Problem 12. Several states

1. Take the stack `StateT Nat (StateT String Id)`. Which state does `get` return?
   How do you reach the other one with an explicit lift?
2. Define a class `MonadStateOf σ m` where `σ` isn't an `outParam`. Write the
   instance for `StateT`, and the one that goes through a `StateT` to reach the
   state below.
3. Write `getThe`, which takes the type of the state you want as an argument.
4. What happens if the two states have the same type? Give two ways to avoid this.
5. Compare with a single state that is a structure with two fields. When is each
   solution better?

### Problem 13. `ManyT`

1. Define `ListT m α` as `m (List α)`, and write `pure` and `bind`. `bind` runs the
   function on each element, from left to right, and concatenates the results.
2. Take `m = WithLog String`. Find three computations for which the associativity
   law fails. Compare the order of the messages.
3. For which monads `m` does the law hold? Which property of `m` is needed?
4. The right definition computes one element at a time: an action of `m` gives
   either the end, or an element and the rest, which is again a `ManyT m α`. Try to
   define this inductive type for any `m`. Read the error. \* Find a function
   `m : Type → Type` for which this type would make Lean's logic wrong. It doesn't
   have to be a monad.
5. \* Here is a definition that Lean accepts. A computation is a function that
   takes two arguments: what to do with an element and with the rest, and what to
   do when there are no elements. It works for every result type `β`:
   `(α → m β → m β) → m β → m β`. Write its `Monad` and `Alternative` instances.
   Prove the three monad laws. Do you need the laws of `m`?
6. \* Write the lift from `m`, and a function that runs the computation and returns
   an `m (List α)`.

### Problem 14. Search with a state

Place n queens on an n × n chessboard, so that no queen attacks another one.
Place them column by column.

1. Write a `Monad` instance for lists. Solve the problem with `StateT` on top of
   it: the state is the list of queens already placed. There are 2 solutions for
   n = 4, 4 for n = 6 and 92 for n = 8.
2. When the search goes back to try another position, who restores the state?
3. \* Now count the boards that the search goes through. Count each board where no
   queen attacks another one, from the empty board to the complete ones. For n = 6,
   you should find 153. In which order must the transformers be?
4. A solver often needs both kinds of state. Give the stack for a search with a
   board that is restored, and a counter that isn't.

### Theory 2

1. In `ExceptT ε m α`, the new effect is inside `m`. In `ReaderT ρ m α`, it is
   outside. In `StateT σ m α`, it is on both sides. Look for the reason in the
   types of `Except`, `Reader` and `State`.
2. `IO` is always at the bottom of a stack. Suppose that there were a transformer `IOT`
   that adds `IO` to any monad. A program in `IOT List` could have two results, after
   printing a different text for each. What should appear on the screen?
3. The function of question 10.2 works for any monad with a state and exceptions.
   Reading only its type, can you tell which balance it leaves after an error? How
   could you tell its user that the monad must restore the state?

---

## Part 4. What `do` does for you

When a question asks you to write a program again without the notation, use only
`bind`, `pure` and transformers.

### Problem 15. Conditions and early return

1. Write an action that prints a warning if a list is empty, with an `if` that has
   no `else`. What does Lean put in the missing branch? What must the type of the
   other branch be?
2. Write it again with `unless`, then without either notation.
3. Write a function that returns the first element of a list that satisfies a
   condition. Write it with recursion and `return`.
4. `return` stops the current `do` block. Which transformer can do this? What is
   the type of the error? Write the function again with your own `ExceptT`, and a
   function `runCatch` that turns the error into the result.
5. Inside a function `String → String`, write `"Hello, " ++ Id.run do return name`.
   Predict the result. Which block does `return` stop?
6. In a `do` block of type `Id Nat`, compare `let y ← do return 5`, on several
   lines, with `let y ← (do return 5)`. In both cases, the next line returns
   `y + 100`. Predict the results.

### Problem 16. Loops

1. Define a class `ForM m γ α`, for the types `γ` that contain elements of type
   `α`. Its operation takes a collection and an action, and runs the action on each
   element. Write the instance for lists.
2. Write the instance for binary trees. Write a third one for a type that contains
   no list: the numbers from n down to 1.
3. Write an instance for the lines of a file that is open for reading. For which
   monads can you write it?
4. Stop a loop early with your own `OptionT`: print the elements of a tree until
   the first negative one.
5. Now do `continue`: print the elements that aren't negative. Where do you put the
   `OptionT` this time?
6. Combine the two: skip the negative elements, and stop at the first zero. How
   many transformers do you need?
7. Switch to Lean's `ForM`. With `ForM.forIn`, give your trees an instance of
   `ForIn`. Rewrite questions 4 to 6 with `for`, `break` and `continue`.
8. Write a `for` loop over two lists of different lengths at the same time. When
   does it stop?
9. Write a `for` loop over the indices of an array, with a proof that each index is
   valid. Use it to get the elements without `!` or `?`.

### Problem 17. Variables that change

1. Write a function that computes the sum and the maximum of a list of natural
   numbers, with `let mut` and `for`. Write it again with your own `StateT`. What
   is the type of the state?
2. Write a function that returns the first partial sum above a limit, or `none`. It
   needs `let mut`, `for` and `return`. Write it again without them, and give the
   type of the stack you used.
3. In a `do` block of type `Except String Nat`, set a variable `x` to 0. Then, in a
   `try`, set it to 1 and throw an error. The `catch` does nothing. Return `x`.
   Predict the result. Compare with the same program in Python.
4. Explain question 3 with the order of two transformers.
5. In each of the following, `x` is declared with `let mut`, then changed somewhere
   inside. Predict which ones Lean accepts:
   - in a branch of an `if`;
   - in a `do` block on the right of `let y ←`;
   - in a `do` block on the right of `let y :=`;
   - in the body of a `for`;
   - in the function given to `forM`;
   - in a local recursive function.
6. Find one rule that explains all the answers.

### Problem 18. Loops without an end

1. Write a program that copies its standard input to its standard output. Write it
   three times: with a `partial` function, with `repeat` and `break`, and with
   `while`.
2. Write the factorial with `while` and two variables, and again as a recursive
   function. Check both on an example with `#eval`.
3. For both, try to prove that the factorial of 3 is 6 with `rfl`. Explain.
4. Prove that your recursive function, applied to n + 1, is n + 1 times its result
   for n. Would you try it for the version with `while`?
5. Write a function of type `Nat → Nat` that never returns. Then try to write one of
   type `Nat → Empty`. Lean refuses the second one. What could you prove if it were
   accepted?

### Problem 19. The tree again

1. Rewrite the program of Problem 1 with everything you saw: `for`, `continue`,
   `unless`, `return`.
2. Between reading a directory and printing it, your program transforms the list of
   entries: it sorts it, and removes the hidden ones. Write these steps as a single
   chain with `|>`, then with `|>.`. Which functions can't be used with the second?
3. Compare the first version of the program with the last one. Which changes made
   it easier to read? Did any make it harder?

### Theory 3

1. `let mut` isn't a real variable. Give a program where you can see the
   difference.
2. A function written with `let mut` and `for` has an ordinary type, such as
   `List Nat → Nat`. What does its caller know about the way it is written?
3. "`do` turns Lean into an imperative language." What is true in this sentence?
   What do you keep that an imperative language doesn't have?

---

## Part 5. Classes and laws

### Problem 20. The laws of the operations

1. State four laws about `get` and `set`: two `set`s in a row, a `get` after a
   `set`, a `set` of what `get` just returned, and two `get`s in a row.
2. Prove them for `StateT`.
3. With these laws only, prove that `modify f` then `modify g` is the same as one
   `modify`.
4. Write an instance of `MonadState` that has the right types, but doesn't satisfy
   the laws.
5. State the laws you expect from `throw` and `tryCatch`. Prove them for `ExceptT`.
6. When a `StateT` is above an `ExceptT`, write `throw` and `tryCatch` for the
   whole stack. Prove that the laws still hold.

### Problem 21. Testing without a disk

The program of Problem 1 needs real files. We want to test it without them.

1. Define a class with the operations that the program needs: list a directory, say
   whether a path is a directory, and print a line.
2. Change the program so that it only uses this class, and not `IO`.
3. Write the instance for `IO`, and check that the program still works.
4. Define a type for imaginary directories, as a tree. Write a pure monad that uses
   it and collects the printed lines, and give it an instance of your class.
5. Test the program with `#guard`: with an empty directory, with hidden files, and
   with a limited depth.
6. Compare with Problem 24 of the sheet on monads, where a program was a value.
   What can you do with one and not with the other?

---

## Part 6. Beyond the book

### Problem 22. `ContT`

1. Define `ContT ρ m α` as `(α → m ρ) → m ρ`. Write its `Monad` instance. Which
   operations of `m` do you use?
2. Prove the three laws. Which laws of `m` do you use?
3. Write the lift from `m`. Prove its two laws. Which laws of `m` do you need this
   time?
4. Write `callCC`. It runs a function, and gives it an "exit" function as its
   argument. Calling the exit function with a value stops everything, and `callCC`
   returns this value. Find its type first.
5. Use `callCC` to write a loop with an early exit. Compare with Problem 15.
6. The type of question 13.5 looks like `ContT`. Compare them.

### Problem 23. Without transformers

1. Take a program that uses `StateT`, `ReaderT` and `ExceptT` together. Write a
   single monad for it by hand, with one definition of `bind`.
2. Prove that it is equivalent to the stack: write the conversions in both directions,
   and prove that they are inverses, and compatible with `pure` and `bind`.
3. Write the program a third time, without any monad: explicit arguments, explicit
   results and `match`.
4. Compare the three versions. Look at the length, at what you see in the types,
   and at the number of functions to change if you add a new effect.

### Problem 24. \* Lifting what comes back

A lift goes from `m` to the stack. Some functions need the other direction.

1. Write `timed`, of type `IO α → IO α`: it runs an action and prints the time it took.
   Try to call it on an action of type `ReaderT ρ IO α`. Why doesn't the lift from
   `IO` help?
2. Write a version of `timed` for `ReaderT ρ IO`. It must call the first one.
3. Do the same for `StateT σ IO`. Check that the changes made to the state by the
   action aren't lost.
4. Do the same for `ExceptT ε IO`. The time must be printed even if the action
   fails.
5. The three versions follow the same steps. Describe these steps, and define a class
   that contains what changes from one transformer to the next. Then write `timed`
   once, for any monad with an instance. Compare your class with Lean's
   `MonadControl`.

### Theory 4

1. Two monads can't always be combined, but each transformer combines with every
   monad. What does a transformer contain that a monad doesn't?
2. A lift that satisfies the two laws is the usual notion of a map between two
   monads. Compare with question 1 of Theory 1 in the sheet on functors.
3. Suppose you have a function from `m` to `n` that satisfies these laws. Write a
   function from `StateT σ m` to `StateT σ n`, and prove that it satisfies them
   too.

---

## To finish

1. Write down, from memory, the types of `ReaderT`, `ExceptT`, `StateT` and
   `WriterT`, and the `bind` of each one.
2. For each pair of transformers that don't commute, give a program where the order
   matters, in one sentence.
3. Take a program you wrote. Which effects does it have? Would you use
   transformers for it, or explicit arguments? Give your reasons.
