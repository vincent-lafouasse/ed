# Functors, applicatives and monads, as exercises

Parts 1 to 6 follow chapter 5 of *Functional Programming in Lean*:
<https://lean-lang.org/functional_programming_in_lean/Functors___-Applicative-Functors___-and-Monads/>.
Part 7 and the theory sections go further.

- Work in your own namespace, and write your own version of every type and class
  named here. Only the basic types are Lean's: numbers, strings, booleans, lists,
  pairs, `⊕`, `Unit` and `Empty`.
- You can reuse the types you defined for the sheet on monads: `Option`, `Except`,
  `WithLog`, `State`, `Reader`, `Many`. Give them instances of the new classes.
- `<$>`, `<*>` and `<|>` belong to Lean's classes. For your own classes, declare
  your own operators.
- Don't use `deriving`. When you need to compare or print the values of a type you
  defined, write the `BEq`, `Repr` or `ToString` instance yourself.
- "Prove" means in Lean if you can, on paper otherwise.
- "Predict" means write down your answer before running the code.
- Questions marked \* are harder, and can be skipped.

---

## Part 1. Structures that extend other structures

### Problem 1. A library catalogue

1. Define a structure `Item` with a title and a boolean that says whether the item
   is available. Define `Book`, which extends `Item` with an author.
2. Write a value of type `Book` twice: once with field names, once with only angle
   brackets.
3. Print the type of the constructor of `Book`. How does Lean store the fields
   that come from `Item`?
4. Write a function on `Item`. Call it on a book with dot notation, then with the
   ordinary function call syntax. One of the two is an error. What does Lean add
   in the other one?
5. Convert a book to an `Item`. Can you get the author back? Compare with
   converting an object to its parent class in an object-oriented language.
6. Define `Recording`, which extends `Item` with a duration, and `AudioBook`,
   which extends both `Book` and `Recording`. Predict how many titles an
   `AudioBook` contains. Check with the type of its constructor.
7. Print the definitions of the conversions from `AudioBook` to `Book` and to
   `Recording`. Explain why they are different.
8. Define two structures that both have a field `n`, a number in one and a string
   in the other. Predict what happens if a third structure extends both.

### Problem 2. Default values

1. Define a structure with a single boolean field `long`. Define a second one that
   extends it with a number of pages, and gives `long` a default value computed
   from the number of pages.
2. Create a value with 10 pages where `long` is true.
3. Make this mistake impossible in three different ways:
   - write a proposition that says the two fields agree, and a function that
     requires a proof of it;
   - add a field to the structure that contains this proof;
   - remove the field `long`, and replace it by a function.
4. What does each solution cost to the person who creates a value? To the person
   who uses it?

### Problem 3. Classes that extend other classes

A class is a structure, so it can extend other classes.

1. Define a class `Semigroup`: an operation, and a proof that it is associative.
   Define `Monoid`, which extends it with a neutral element, and `Group`, which
   extends `Monoid` with inverses.
2. Write the `Group` instance of the integers with addition.
3. Write a function that combines the elements of a non-empty list, for any
   semigroup. Call it on integers. You never wrote a `Semigroup` instance for
   them: where does Lean find it?
4. Define `CommSemigroup`, then `CommMonoid`, which extends `Monoid` and
   `CommSemigroup`. How many proofs of associativity does an instance contain?
5. Integers are also a monoid with multiplication. Give this second instance, and
   check which of the two Lean chooses. Then define a structure around `Int` that
   lets the user choose.
6. Add to `Monoid` a function `npow` (combine an element with itself `n` times),
   with a default definition. Replace this default by a faster one for the natural
   numbers with addition. Which law must be added to `Monoid`, so that a wrong
   `npow` is impossible?

---

## Part 2. Functors

### Problem 4. The class

1. Define a class `Functor` with a single operation, `map`.
2. Write the instances for `Option`, `Except ε`, lists, `Many`, binary trees,
   `WithLog ω`, `State σ` and `Reader ρ`.
3. Fix a type `α`. Write the instance for the pairs `α × β`: `map` changes the second
   element. Then try to write one where `map` changes the first element. What is the
   problem?
4. State the two laws: `map` of the identity is the identity, and `map` of a
   composition is the composition of the two `map`s. Prove them for the instances
   above.
5. Each of the following replaces `map` by a wrong version. For each one, say
   which of the two laws hold. Prove those, and give a counterexample for the
   others.
   - `Option`: `map` always returns `none`.
   - lists: `map` also reverses the list.
   - `WithLog Unit`: `map` also adds one item to the log.
6. \* Find a `map` for lists that satisfies the identity law but not the
   composition law. You will need `open Classical`, because an ordinary program
   can't test whether a function is the identity.

### Problem 5. Combining functors

1. Suppose `f` and `g` are functors. Write the instance for the type
   `f (g α)`, and prove the laws. Compare with question 4 of Theory 2 in the sheet
   on monads.
2. Do the same with `f α × g α`, and with `f α ⊕ g α`.
3. Try to write `map` for `α → Bool`, and for `α → α`. What goes wrong?
4. For `α → Bool`, you can write a function similar to `map` if the function it
   receives goes in the other direction. Write it. Define the class of all types that
   have such an operation, and state its two laws.

### Theory 1

1. Let `f` and `g` be functors, and let `h` be a function `f α → g α` defined for
   every `α`. Write down what it means for `h` to be compatible with `map`.
2. Prove this property for the function that returns the first element of a list in an
   `Option`, and for `reverse`. The length of a list has the type `List α → Nat`, and
   `Nat` isn't of the form `g α`. Find a functor `g` that lets you state the property
   for it too, and prove it.
3. A function `List α → List α` that works for every `α` can't look at the
   elements. Suppose it sends `[0, 1, 2]` to `[2, 0, 0]`. What does it do to
   `["a", "b", "c"]`? Prove it, using question 1.
4. Functors were defined in category theory first. What are the two categories
   here? What are the objects, and what are the arrows? What does question 1
   define?

---

## Part 3. Applicative functors

### Problem 6. Functions with several arguments

1. You have a function `α → β → γ`, an `Option α` and an `Option β`, and you want
   an `Option γ`. Try to do it with only `map`. Which type do you get after the
   first step, and why can't you continue?
2. Write `seq` for `Option`. It takes an `Option (α → β)` and an `Option α`, and
   returns an `Option β`.
3. Use it to finish question 1, then to apply a function with three arguments. How
   many new functions do you need for a function with ten arguments?
4. Declare an infix operator for `seq`. Should it be left or right associative, so
   that no parentheses are needed?
5. In Lean, the second argument of `seq` has the type `Unit → f α`. Write `seq`
   for `Option` with this type. Then write a slow computation, and use it as the
   second argument when the first is `none`. Measure the time with both versions.
6. Change the declaration of the operator so that its user doesn't have to write
   the `Unit →` function.

### Problem 7. The class

1. Define a class `Applicative` that extends `Functor` with `pure` and `seq`. Give
   `map` a default definition that uses `pure` and `seq`.
2. Write the instances for `Option`, `Except ε`, `WithLog ω`, `State σ` and
   `Reader ρ`.
3. Write the instance for lists where `seq` applies every function to every
   argument. Predict its result with the two functions `(· + 1)` and `(· * 10)`,
   and the arguments 1, 2 and 3.
4. There is another natural `seq` for lists: the first function with the first
   argument, the second with the second, and so on. Write it. Which list should
   `pure x` be? Prove that no list is correct.
5. Define `Stream α` as `Nat → α`, and write the `seq` of question 4 for streams.
   You already wrote this instance under another name. Which one?
6. Take a finite list of streams. Turn it into a stream of lists: the first list
   contains the first element of each stream, and so on. Use recursion on the list,
   and only `pure`, `map` and `seq` for the streams.
7. Fix a type `α`, and try to write `pure` for the pairs `α × β`. What is missing?
   Write the instance when `α` is a monoid. Which type of the sheet on monads is a
   special case?
8. Define `Const ω α`, which is just `ω`: the type `α` isn't used. Write its
   `Functor` instance, and its `Applicative` instance when `ω` is a monoid.

### Problem 8. Reporting every error

In the sheet on monads, Problem 21 collected all the errors with a function
written for that purpose. Here, `seq` does it.

1. Define a type for non-empty lists, and the concatenation of two of them.
2. Define `Validate ε α`: either a result, or a non-empty list of errors.
3. Write its `Functor` and `Applicative` instances. `seq` keeps the errors from
   both sides.
4. Define `Subtype`: a structure that contains a value, and a proof that this value
   satisfies a proposition. Then switch to Lean's, to get the notation
   `{x : α // p x}`.
5. A player signs up for a chess tournament. The form contains three strings: a
   name, a year of birth and a rating. Define the type of forms, then the type of
   valid players:
   - the name isn't empty;
   - the year is a number between 1900 and the current year, which is a parameter
     of the type;
   - the rating is a number between 1000 and 3000.
6. The year and the rating need two checks: the text is a number, then this number
   is in the right range. The second check needs the result of the first. Write a
   function `andThen` for `Validate`, then a validator for each of the three fields.
7. Combine the three validators with `pure` and `seq`. You shouldn't need `match`.
   Why is `andThen` not the right tool here?
8. Test a form with an empty name, `abc` as the year and 5000 as the rating.
   Predict the number of errors first.

### Problem 9. `traverse`

1. Write `traverse`, which applies a function `α → f β` to every element of a
   list, and returns an `f (List β)`. `f` can be any applicative functor. Compare
   with `mapM`.
2. Use it with `Validate` to check a list of forms.
3. Predict the result of `traverse` with the function that sends `n` to the list
   `[n, n + 1]`, on the list `[0, 10, 20]`. Which applicative is used?
4. Use `traverse` with `Const` to compute the sum of a list. Then use it to
   collect all the elements that satisfy a condition.
5. Use `traverse` with `Id`. What do you get?
6. Write `traverse` for binary trees. Without any new recursive function, get:
   - the sum of a tree;
   - the list of its elements;
   - a check that all its elements are positive;
   - the numbering of the sheet on monads, Problem 4.
7. Write `sequence`, which turns a `List (f α)` into an `f (List α)`. Then write
   `traverse` using only `sequence` and `map`.

---

## Part 4. The laws

### Problem 10. The applicative laws

1. State the four laws in Lean:
   - identity: `seq (pure id) v` is `v`;
   - composition: `seq u (seq v w)` is the same as composing the functions in `u` and
     `v`, then applying the result to `w` with `seq`. To compose them, use `pure`,
     `seq` and `∘`;
   - homomorphism: `seq (pure f) (pure x)` is `pure (f x)`;
   - interchange: `seq u (pure x)` is the same as `seq (pure g) u`, where `g` takes a
     function and applies it to `x`.
2. Prove them for `Option` and `Validate`. Which property of the concatenation of
   errors do you need?
3. Each of the following changes what `Validate` does when both sides have errors.
   For each one, say whether the four laws still hold.
   - It keeps only the errors of the second side.
   - It puts the errors of the second side first.
   - It puts all the errors together, then adds the message "several errors".
4. Prove that the default `map` satisfies the two functor laws, using the four
   applicative laws.
5. Here is another way to define an applicative functor: a value of type
   `f Unit`, and a function `f α → f β → f (α × β)`. Write these two with `pure`
   and `seq`. Then write `pure` and `seq` with these two and `map`.
6. \* State the laws of this second version. Which laws of Problem 3 do they look
   like?

### Problem 11. Every monad is an applicative functor

1. Define a class `Monad` that extends `Applicative` with `bind`. Give `seq` a
   default definition that uses `bind` and `pure`.
2. Prove that this `seq` satisfies the four applicative laws, using the three monad
   laws. The composition law is long: write one step per line, and name the law
   used at each step.
3. Use the default `seq` with `Option`, `Except` and `State`. By hand, replace
   `bind` and `pure` by their definitions, and simplify. Do you get the functions
   of Problem 7?
4. The function `andThen` of Problem 8 has the type of `bind`. Prove that it
   satisfies the three monad laws.
5. Yet `Validate` must not have a `Monad` instance with this `bind`. Find two
   values for which the default `seq` and the `seq` of Problem 8 give different
   results.
6. Someone replaces a `seq` by a `bind` in a program that works for any monad.
   Which rule must every `Monad` instance follow for this to be safe?
7. For `State`, write a `seq` that runs its second argument first. Does it satisfy
   the four laws? Is it compatible with `bind`?
8. \* Generalise the previous question: for any applicative `f`, define
   `Backwards f`, which runs the effects in the opposite order. Prove its laws. Use
   it with `traverse` to number the nodes of a tree from right to left.

### Problem 12. Applicatives that aren't monads

1. Prove that `Const ω` has no `Monad` instance that satisfies the laws, if `ω` has
   at least two elements. Hint: compare `pure true` and `pure false`.
2. Suppose `f` and `g` are applicative. Write the instance for `f (g α)`. Compare
   with question 4 of Theory 2 in the sheet on monads. \* Prove the laws.
3. Define `Form α`: a list of field names, and a function that takes the answers to
   all the fields and returns an `α`. Write its `Applicative` instance.
4. Rewrite the validator of the chess form as a `Form`: its result, once the answers
   are given, is a `Validate`. Print the names of all the fields, before any answer
   is given.
5. Try to write `bind` for `Form`. Which step is impossible?
6. In a few sentences: what do the users of an abstraction gain when it is a monad
   and not just an applicative functor? What do its authors lose?

### Theory 2

1. Compare the types of `map`, `seq` and `bind`, with their arguments in the same
   order (first the function, then the value). What changes from one to the next?
2. Take a program written with only `pure`, `map` and `seq`. Can the number of
   effects depend on a result? Give an example with `Many`.
3. For which applicatives of this sheet can the two arguments of `seq` be computed
   in parallel, without changing the result?
4. For `Except`, `seq` stops at the first error. For `Validate`, it doesn't. Both
   satisfy the laws. What does this say about the laws?

---

## Part 5. Choosing between several possibilities

### Problem 13. `Alternative`

1. Write `orElse` for `Option`: it returns its first argument, unless it is `none`.
   Why should the second argument have the type `Unit → Option α`?
2. Write `orElse` for `Validate`. If both sides fail, it returns all the errors.
3. Define a class `Alternative` that extends `Applicative` with `orElse` and with a
   value `failure`. Write the instances for `Option`, lists and `Many`.
4. Try to write the instance for `Validate`. What is missing? Which change to the
   type `Validate` would make it possible, and what would you lose?
5. Which laws should `failure` and `orElse` satisfy? Prove them for the instances
   you wrote.
6. Write `guard`, which takes a decidable proposition, and fails if it is false.
   What is its result type?
7. Use `guard` with `Many` to find all the right-angled triangles whose sides are
   integers up to 20, with a < b < c. You should find 6.
8. Write `optional`, which never fails: it returns an `Option` instead.

### Problem 14. A form with three cases

A payment is made in one of three ways:

- by card, with a number of 16 digits and the name of the owner;
- by transfer, with an account number that isn't empty;
- in cash, if the amount is at most 1000.

The form has four strings: the kind of payment, a number, a name and an amount.

1. Define the type of valid payments, with one constructor for each case. Use
   subtypes for the conditions.
2. Write a function `checkThat`, which takes a boolean and an error, and returns a
   `Validate ε Unit`.
3. For each case, write a validator that first checks the kind of payment. The
   result of this check isn't used: how do you get rid of it with `pure` and `seq`?
4. Write `seqRight`, which keeps only the second result, and `seqLeft`, which keeps
   only the first. Both still have the effects of the two sides. Rewrite question 3
   with one of them.
5. Combine the three validators with `orElse`. Test a correct form for each case.
6. Test a form whose kind of payment is `cheque`. Read the errors as if you were
   the person who filled in the form. What is wrong with them?

### Problem 15. Better error messages

1. Replace the non-empty list of errors in `Validate` by a type `ε`. Which class
   must `ε` have an instance of, for `seq` and `orElse` to work?
2. Write `mapErrors`, which applies a function to the errors.
3. Define a type of error trees: a message about a field, a tree with a title (such
   as "payment by card"), or two trees.
4. Two trees of errors can be combined for two different reasons: the user must fix
   both, or fixing one of them is enough. Change the type so that a tree says which
   one it is. For each of `seq` and `orElse`, which reason applies?
5. Rewrite the validator of Problem 14 with these errors.
6. Write a function that prints a tree of errors for the user, with indentation.
7. Check the composition law again with this type of errors. Does it still hold?
   Does it matter for the user?

---

## Part 6. Universes and complete definitions

### Problem 16. The types of types

1. Predict the type of each of these, then check with `#check`:
   - `Nat`, `Type` and `Prop`;
   - `Nat → Type` and `Type → Nat`;
   - `Type → Type 2`;
   - `∀ n : Nat, n = n`, and `Type → 1 = 1`;
   - `List Type` and `List Prop`.
2. Define your own lists, with `α : Type`. Try to make a list that contains the
   types `Nat` and `Bool`. Read the error.
3. Replace `Type` by `Type 1`, both for `α` and for the lists. Can you make this
   list now? Can you still make a list of numbers?
4. Write one definition that works for both.
5. Define your own `⊕` with a single universe variable. Find two types it can't
   combine. Fix it with two variables. In which universe is the result?
6. Define a type `Showable`: a value of any type, together with a `ToString`
   instance for this type. In which universe must it be? Read the error you get
   with a smaller one.
7. Make a list with a number, a string and a boolean, using `Showable`, and print
   it. What else can you do with its elements?
8. `∃` also hides a value, but `∃ n : Nat, p n` is a `Prop`. Try to write a
   function that takes a proof of it and returns the number. Read the error. Why
   must Lean refuse?

### Problem 17. Lean's definitions

1. Print Lean's `Functor`, `Applicative` and `Monad`. Write your own versions
   again, with all the fields, all the default definitions, and the most general
   universes.
2. Explain why `Functor f` is not in `Type`, even when `f` is `Type → Type`.
3. `Functor` has a field that can be written with `map`. Why have a field for it?
   Give an instance where another definition is faster.
4. Simplify by hand the default definitions of `seqLeft` and `seqRight` for
   `Option` and `Except`.
5. For a monad, `seqLeft` has one default definition in `Applicative` and another
   one in `Monad`. Prove that they are equal, using the laws.
6. Give your `State` an instance of Lean's `Monad`, then of `LawfulMonad`. Look for
   the theorem that lets you prove only the three laws.
7. Prove, for any lawful monad, that `map f` then `map g` is the same as one `map`.
   Do it once by hand, and once with `simp`.

### Theory 3

1. Explain Russell's paradox in a few lines. What would play the role of the set of
   all sets, if `Type` had the type `Type`?
2. Cantor's theorem: prove in Lean that no function `f : α → (α → Prop)` reaches
   every predicate. It takes a few lines. Compare the main step with question 1.
3. The type `List` itself, without an argument, can be an element of a list. How
   can this work without a paradox?
4. Why can a function type like `Type → 1 = 1` be a `Prop`, although its argument
   is in a large universe?

---

## Part 7. Beyond the book

### Problem 18. The Yoneda lemma

Let `f` be a functor.

1. Take an `x : f α`. For every type `β`, it gives a function `(α → β) → f β`.
   Which one?
2. Define `Yoneda f α`: a function that, for every `β`, takes an `α → β` and
   returns an `f β`. In which universe is it?
3. Write the two conversions between `f α` and `Yoneda f α`.
4. One of the two compositions is the identity because of a functor law. Prove it.
5. Try to prove the other one. What is missing? Add it to the definition as a
   field, and finish the proof.
6. Write the `Functor` instance of `Yoneda f`. Where is `map` of `f` used?
7. Apply ten `map`s to a large list, directly, and through `Yoneda`. How many times
   is the list traversed in each case?

### Problem 19. Comonads

1. Reverse the arrows in the types of `pure` and `bind`. Define the class
   `Comonad` that you get, with operations `extract` and `extend`.
2. Reverse the three laws in the same way.
3. Write the instance for the pairs `ρ × α`, where `ρ` is fixed. Which monad does
   it remind you of?
4. Write the instance for the streams of Problem 7: `extract` returns the first
   element. Prove the laws.
5. Use `extend` to replace each element of a stream by the average of itself and
   the two that follow.
6. Define an infinite row of cells, with a current position. Write its `Comonad`
   instance.
7. A cellular automaton computes the new state of a cell from its own state and
   those of its two neighbours. Choose a rule, and print 20 generations, starting
   from a single live cell.

### Problem 20. \* Parsers that know what they accept

1. Define a type of parsers with two parts: static information, and a function that
   does the parsing. The static information says whether the parser accepts the
   empty string, and which characters it can start with.
2. Write its `Applicative` and `Alternative` operations.
3. Use the static information to choose between two alternatives by looking at the
   next character only, without going back.
4. Detect at construction time that two alternatives can start with the same
   character.
5. Why can't this type have a `Monad` instance?

### Theory 4

1. For each type of this sheet, say which classes it has an instance of: `Functor`,
   `Applicative`, `Alternative`, `Monad`. Find an example that is a functor and
   nothing else, one that is applicative but not a monad, and one that is a monad
   but not `Alternative`.
2. A type can have two different `Applicative` instances. You saw two examples. Can
   a type have two different `Functor` instances that satisfy the laws? Try with
   lists, and explain what question 3 of Theory 1 says about it.
3. `Applicative` extends `Functor`, and `Monad` extends `Applicative`. What would
   be lost if the three classes were independent?

---

## To finish

1. Write down, from memory, the operations and the laws of the three classes.
2. For each of the three, find a program that needs exactly this class, and for
   which the next one would be too much.
3. Look at a program you wrote with a monad. Which parts of it only need `seq`?
   Which only need `map`?
