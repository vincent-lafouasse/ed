# The classes of Haskell, as exercises

Parts 1 to 5 cover classes that Haskell has and that Lean's core library doesn't.
The choice follows the Typeclassopedia: <https://wiki.haskell.org/Typeclassopedia>.
Read its section on a class before or after the problems, as you prefer. Part 6
goes further.

- Work in your own namespace, and write every class named here, with its laws.
- `Functor`, `Applicative`, `Monad` and `Alternative` can be yours or Lean's. Take
  Lean's when you want to use `do`.
- Put the laws in the class when you can prove them without trouble. Otherwise,
  put them in a second class, as Lean does with `Monad` and `LawfulMonad`.
- Don't use `deriving`. When you need to compare or print the values of a type you
  defined, write the `BEq`, `Repr` or `ToString` instance yourself.
- "Prove" means in Lean if you can, on paper otherwise.
- "Predict" means write down your answer before running the code.
- Questions marked \* are harder, and can be skipped.

`Traversable`, `Comonad` and a first version of `Monoid` are in the sheet on
functors. This sheet builds on them.

---

## Part 1. `Semigroup` and `Monoid`

### Problem 1. Many instances

1. Define `Semigroup` and `Monoid`, with their laws. Choose an operator.
2. `Nat` has at least four useful instances: sum, product, maximum, minimum. Define
   a structure around `Nat` for each one. Which of the four isn't a monoid?
3. Do the same for `Bool`, with "and" and "or".
4. Write the instances for lists, for `Unit`, and for the functions `α → α`. Which
   operation do you use for the functions?
5. Write the instance for the pairs `α × β`, and for the functions `α → β`. What
   must `α` and `β` be in each case?
6. There are three natural instances for `Option α`: keep the first value, keep the
   last value, or combine the two values. Write all three. For the third one, which
   class does `α` need?
7. Use question 6 to turn any semigroup into a monoid. Which instance of question 2
   can you repair in this way?

### Problem 2. Repeating an operation

1. Write `mconcat`, which combines all the elements of a list.
2. Write `mtimes n x`, which combines `x` with itself `n` times. First, use `n`
   operations. Then use about log₂ n: how do you go from `n / 2` to `n`?
3. Prove that both versions are equal. Which law do you need?
4. Define 2 × 2 matrices of natural numbers, with their product as a monoid. Use
   `mtimes` to compute the 100th Fibonacci number. You should find
   354224848179261915075.
5. For lists, compare the speed of both versions. Is the fast one still faster?

### Problem 3. Comparing

Lean's `Ordering` has three values: `lt`, `eq` and `gt`.

1. Give it a `Monoid` instance, such that the comparison of two pairs is the
   comparison of their first elements, combined with that of their second elements.
2. Which instance of Problem 1 do you now get for the functions
   `α → α → Ordering`?
3. Sort a list of words by length, and by alphabetical order when the lengths are
   the same. The comparison should be a single expression.
4. Write `descending`, which reverses a comparison. Use it in question 3 for the
   length only.

### Problem 4. Cutting the work into pieces

An operation that is associative can be computed in pieces: cut the input anywhere,
compute each piece separately, then combine the results.

1. Compute the number of elements, the sum and the maximum of a list, going through
   it only once. Use a single monoid, built with Problem 1. Get the average from the
   result.
2. We want to know whether the parentheses of a text match. In a piece of this text,
   such as `a)b)c(`, some parentheses have their partner in another piece. Find two
   numbers that describe a piece, and that let you combine two pieces without looking
   at their text again.
3. Define this type and its operation. Prove that it is a monoid.
4. Write the function that checks a text, by cutting it in two halves, then each
   half in two, and so on. Check that you get the same answer as with a simple loop.
5. \* Do the same to count the words of a text. The difficulty is a word that is cut
   in two. What must you remember about the two ends of a piece?
6. Give an example of a function on lists that can't be computed in this way: knowing
   its result on both halves isn't enough to know its result on the whole list.

### Problem 5. Questions about a range

1. Define a binary tree with the elements in the leaves. Each node also contains the
   combination, for some monoid, of all the elements below it.
2. Write the function that builds this tree from a list. Write the one that changes
   an element. How many nodes does it change?
3. Write a function that combines the elements between two positions. It must not
   visit all of them.
4. Use the same tree, with different monoids, to answer these questions about a
   range: its sum, its maximum, whether it is sorted.
5. For the last one, what does your monoid contain?

### Theory 1

1. A homomorphism is a function between two monoids that respects the operation and
   the neutral element. State it in Lean. Prove that the length of a list is one. Is
   `reverse` one?
2. Prove that `mconcat` of a concatenation is the combination of the two `mconcat`s.
   Which sentence of Problem 4 does it prove?
3. Lists are the free monoid: for any monoid `β`, a homomorphism from `List α` to `β`
   is the same thing as a function `α → β`. Write the two conversions, and prove that
   they are inverses.
4. Can a monoid have two different neutral elements? Can a type have two different
   `Monoid` instances with the same operation?
5. In Haskell, each type has at most one instance of a class. What happens in Lean if
   you declare both the sum and the product for `Nat`? Give an advantage and a danger
   of Lean's choice.

---

## Part 2. `Foldable`

### Problem 6. The class

1. Define a class `Foldable` with a single operation, `foldMap`. It takes a function
   from the elements to a monoid, and a container, and combines all the results.
2. Write the instances for lists, `Option`, binary trees, and the pairs `α × β` with
   `α` fixed.
3. Without any new recursive function, write these functions for any `Foldable`:
   `toList`, `length`, `sum`, `any`, `all`, `elem`, `find?` and `maximum`. For each
   one, name the monoid.
4. What is the length of the pair `(2, 3)`? What do you think of this?
5. Prove that `length` is the length of `toList`, for any `Foldable`. If you can't,
   which law is missing in the class?

### Problem 7. `foldr`

1. Add `foldr` to the class, and write `foldMap` from it.
2. In the other direction, write `foldr` from `foldMap`. Hint: use the monoid of the
   functions `β → β`.
3. Write `foldl` from `foldMap` too. What must change in the monoid?
4. In Haskell, each of the two operations has a default definition that uses the
   other, and the author of an instance writes only one of them. Do the same in Lean.
   Then write an instance with neither. Compare what the two languages do.

### Problem 8. What a fold can't see

1. Find two different trees that no function written with `foldMap` can distinguish.
2. Deduce that the depth of a tree can't be computed with `Foldable`.
3. Write the function `fold` that is specific to your trees: it takes one argument
   for each constructor. Use it to compute the depth, the mirror image, and
   `foldMap`.
4. Which function does Lean generate for each inductive type, that is similar to
   question 3 but more general?
5. A type can have several `Foldable` instances. Write three for trees, with
   different orders. How does the user choose?

### Problem 9. Effects without results

1. Write `traverse_`, which runs an action on each element and ignores the results.
   It works for any `Foldable` and any applicative functor.
2. Write `traverse_` with `foldMap`. To do so, make `f Unit` a monoid: what are its
   operation and its neutral element? Prove its laws. Which laws of `f` do you use?
3. Write `asum`, which tries the actions of a container one after the other until one
   succeeds.
4. Compare `traverse_` with the `ForM` of the sheet on transformers.

---

## Part 3. `Traversable` and functors with two arguments

### Problem 10. `Traversable`

1. Define a class `Traversable` that extends `Functor` and `Foldable` with
   `traverse`. Write the instances for lists, `Option`, trees and pairs.
2. Write `map` and `foldMap` using only `traverse`. Which applicative functor do you
   choose for each one?
3. Prove that if `f` and `g` are traversable, then so is `f (g α)`. Write a function
   that goes through a list of trees.
4. State the two laws: one with the identity functor, one with the composition of
   two applicative functors.
5. Which law do these wrong versions of `traverse` for lists break?
   - it runs every action twice, and keeps the second result;
   - it returns the list in reverse order;
   - it ignores the last element.
6. Define finite sets as lists without duplicates. Write `Foldable`. Then explain why
   there is no good `Traversable` instance.

### Problem 11. What `traverse` gives you

Use only `traverse` in this problem: no new recursive function.

1. Write `mapAccum`, which goes through a container with an accumulator, and returns
   both the new container and the final accumulator. Use it to number the elements.
2. Replace each element of a tree by the sum of all the elements before it.
3. Write a function that takes a container and a list, and puts the elements of the
   list in the container, in order. It returns an `Option`, in case there aren't
   enough.
4. Use question 3 to reverse the elements of a tree without changing its shape. Then
   sort them.
5. \* Replace each element of a tree by its difference with the maximum of the tree.
   Programs that need the maximum before they start usually go through the tree
   twice. In Haskell, laziness allows a trick to do it once. Can you do it once in
   Lean, by returning a function?

### Problem 12. `Bifunctor`

1. Define a class `Bifunctor`, for the types with two arguments, where `map` can
   change both. Write the instances for pairs, `⊕`, `Except` and `Const`.
2. Write `first` and `second`, which change only one side. Then write the operation of
   question 1 with these two. In which order do you apply them? Does it matter?
3. State the laws. Prove that the laws of `Functor` follow, when one argument is
   fixed.
4. Write a function that swaps the two sides of a pair, and another for `⊕`. Prove that
   you can swap before or after changing both sides, as long as you also exchange the
   two functions.

### Problem 13. `Contravariant`

You wrote this class in the sheet on functors, for `α → Bool`: its operation goes from
`α → β` and `f β` to `f α`.

1. Write the instances for the comparisons `α → α → Ordering`, for the relations
   `α → α → Bool`, and for the functions `α → γ` with `γ` fixed.
2. A person has a name and an age. From the comparison of strings and that of
   numbers, get a comparison of persons: by age, then by name. Use this class and
   Problem 3.
3. Compose two contravariant functors. What do you get? Compose a contravariant
   functor with an ordinary one.
4. Take the type `(α → Bool) → Bool`. Is it covariant or contravariant in `α`? Find a
   rule that gives the answer for any type built with arrows.

### Theory 2

1. Applicative functors can be defined with pairs, as in Problem 10 of the sheet on
   functors. What would the same definition give with `⊕` instead of pairs? Which
   class is it close to?
2. `traverse` exchanges two layers: a `t (f α)` becomes an `f (t α)`. When `f` and `t`
   are both monads, this is the function that was missing to combine them. Go back to
   question 4 of Theory 2 in the sheet on monads, and write `bind` for `m (n α)` when
   `n` is traversable. Do the laws always hold? Think about `ListT`.

---

## Part 4. Failure, and recursion through values

### Problem 14. `MonadFail`

1. In a `do` block, write a `let` with `←` and a pattern that doesn't cover all the
   cases, such as `some x`. What does Lean ask you to do? What does Haskell do?
2. Define the class `MonadFail`, and its law. Write the instances for `Option`, lists
   and `Except String`.
3. Explain why `State σ` and `Reader ρ` have no such instance.
4. Compare the two languages on this point: which one do you prefer, and why?

### Problem 15. Laws that aren't always true

Here are four possible laws for an `Alternative`:

- left zero: `failure`, then anything, is `failure`;
- right zero: anything, then `failure`, is `failure`;
- left catch: `pure a <|> x` is `pure a`;
- left distribution: applying `a <|> b` to `c` is the same as applying `a` to `c`, or
  else `b` to `c`.

1. Make a table that says which laws hold for `Option`, for lists, for
   `StateT σ Option`, and for `ExceptT String (State σ)`.
2. Prove one "yes" and one "no" for each law, when they exist.
3. A program works for every `Alternative`. You want to prove something about it. Which
   of the four laws can you use in the proof?
4. Write `some` and `many`, which repeat an action until it fails. Try to write them
   for every `Alternative`. What is the problem? What do they do on
   `some 1 : Option Nat`?
5. Find an additional condition that makes `many` terminate for a parser.

### Problem 16. What Lean can't have

1. In Haskell, `fix f` is a value `x` such that `x = f x`, for any `f : α → α`. Suppose
   that Lean had a function `(α → α) → α` for every type `α`. Prove `False` from it.
2. `MonadFix` has an operation `mfix`, of type `(α → m α) → m α`. Do the same proof for
   the monad `Id`.
3. For which monads can you write a function of this type in Lean, for every `α`? Try
   `Option`, lists, `State σ` and `Reader ρ`.
4. Some functions do have a fixed point that you can compute. Take the type
   `Nat → Option β`. Read what `partial_fixpoint` does in Lean, and use it to define a
   recursive function on this type that doesn't always terminate. Which condition does
   Lean check?
5. In Haskell, a list can be infinite, and the same type is used for finite lists.
   Which instances of this sheet have the right type in Haskell, but don't always
   terminate?

---

## Part 5. `Category`, `Arrow` and `Comonad`

### Problem 17. `Category`

1. Define a class `Category`, for a type `cat α β` with two arguments. It has an
   identity and a composition. State the laws.
2. Write the instances for the functions `α → β`, and for the functions `α → m β`
   where `m` is a monad. Which laws of `m` do you need?
3. Write the instance for the functions that can be reversed: a pair of functions,
   with proofs that they are inverses.
4. Write the instance for the relations `α → β → Prop`. To which monad does it
   correspond, if you apply question 2?
5. A monoid is a category with a single object. How do you write it with this class?
6. In this class, the objects are always types. Define a more general one, where the
   objects can be of any type. Use it for the matrices of numbers: the objects are
   the dimensions. Then use it for the turnstile of the sheet on dependent types.

### Problem 18. `Arrow`

1. Define a class `Arrow` that extends `Category` with two operations: `arr`, which
   turns a function into an arrow, and `first`, which applies an arrow to the first
   element of a pair and leaves the second unchanged.
2. Write the instances for `α → β`, and for `α → m β`.
3. Write these with `arr`, `first` and the composition only:
   - `second`;
   - an arrow that applies two arrows to the two elements of a pair;
   - an arrow that gives the same input to two arrows, and returns both results.
4. For `α → m β`, in which order are the effects of question 3 executed? Is there a
   second possible definition?
5. Compute the average of a list as an arrow, from the sum, the length and the
   division.

### Problem 19. Machines

A machine receives inputs one at a time. For each one, it returns an output, and it may
change its internal state.

1. In Haskell, a machine is a function that takes an input, and returns an output and
   the next machine. Try this definition as an inductive type in Lean. Lean accepts
   it, and yet it is useless. Why? \* Prove it.
2. Use another definition: a type for the state, an initial state, and a function for
   one step. The type of the state is part of the machine. In which universe is the
   type of machines?
3. Write a function that runs a machine on a list of inputs.
4. Write the `Category` and `Arrow` instances. What is the state of a composition?
5. The laws of `Category` aren't true with `=`. Why? Define when two machines are
   equivalent, and prove one of the laws in this sense.
6. Write two machines: the sum of the inputs so far, and the number of inputs so far.
   Combine them with the operations of Problem 18 to compute the average so far. Then
   write a machine that returns the previous input, and use it to compute the
   difference between each input and the one before.
7. Write `loop`. It takes a machine from `α × δ` to `β × δ`, and returns a machine from
   `α` to `β`. The `δ` that comes out at one step goes back in at the next step. Which
   additional argument do you need for the first step?
8. Write a counter with a reset button. The input is a boolean, and `true` puts the
   counter back to 0. For the inputs false, false, false, true, false, the outputs are
   0, 1, 2, 0, 1. Use `loop`, on a machine whose own state is `Unit`.

### Problem 20. Choosing a path

1. Define `ArrowChoice`, which extends `Arrow` with `left`: it applies an arrow to the
   values on the left of a `⊕`, and leaves the others unchanged. Write the instances
   for the functions, for `α → m β`, and for machines.
2. Write an arrow that takes an `α ⊕ β`, and uses a different arrow for each side.
3. Define `ArrowApply`, whose operation takes a pair of an arrow and its input, and
   applies the arrow. Write it for `α → m β`. What goes wrong with machines?
4. Show that an `ArrowApply` gives a monad. Which type is the monad?
5. Take a program in each of these classes: `Applicative`, `Arrow`, `ArrowChoice`,
   `ArrowApply`, `Monad`. Can the next step depend on a result? Can you know all the
   possible steps before you run the program? Answer both questions for each class.

### Problem 21. Comonads, again

The sheet on functors defines `Comonad`, with instances for pairs, streams and a row of
cells.

1. Write `duplicate`, of type `w α → w (w α)`. Write it from `extend`, then `extend`
   from it. State the laws with `duplicate`.
2. Take trees that are never empty, with one element at each node. `extract` returns
   the element at the root. What does `extend` do? Use it to replace each element by
   the size of the tree below it.
3. Define `Store σ α`: a function `σ → α`, and a position of type `σ`. Write its
   `Comonad` instance.
4. Use `Store` with a pair of integers as the position to write the rule of the Game
   of Life in one function. Check that after 4 generations, a glider has the same
   shape, one cell further in each direction.
5. Run 10 generations. Why is it so slow? Fix it without changing the rule.
6. When `ρ` is a monoid, the functions `ρ → α` are a comonad. Write the instance. Which
   instance of the previous sheet is a special case?

### Theory 3

1. Composing the functions `w α → β` for a comonad `w` gives a category. Define it, and
   compare its laws with those of `Comonad`.
2. "A monad is a monoid in the category of endofunctors." You have all the pieces: what
   are the objects and the arrows of this category? What replaces the pair `α × α`?
   What are the operation and the neutral element?
3. Which laws of this sheet did you have to assume, because you couldn't put them in
   the type? In Haskell, where are these laws written?

---

## Part 6. Beyond the Typeclassopedia

### Problem 22. `Selective`

Between applicative functors and monads, there is a class for programs that can skip an
effect.

1. Its operation takes an `f (α ⊕ β)` and an `f (α → β)`, and returns an `f β`. When is
   the second argument needed? Define the class.
2. Write the operation for any monad. Then write it for any applicative functor. How do
   the two differ?
3. Use it to write `ifS`, which takes an `f Bool` and two actions, and runs only one of
   them.
4. Write the instance for `Validate`. What does `ifS` do when the condition itself
   contains an error?
5. Write an instance for `Const ω` that collects all the effects that may happen. Why is
   this impossible with a monad?

### Problem 23. `Representable`

Some functors are the same thing as functions from a fixed type `ρ`.

1. Define this class, with a type `ρ` and two conversions that are inverses. Write the
   instances for `α × α`, for streams, and for the vectors of length `n`.
2. Explain why lists and `Option` have no such instance.
3. Get a `Monad` instance for every representable functor, with its laws. What does
   `bind` do for `α × α`?
4. A function `Nat → α` that is slow can be replaced by a table. Use this class to
   write a function that computes each value at most once, for the indices from 0 to
   n − 1.

### Problem 24. Lenses

A lens gives access to a part of a larger value: it can read it, and change it.

1. Define a lens from `σ` to `α` as a structure with two functions: `get` and `set`.
   Write the lenses for the two elements of a pair, and for a field of a structure of
   your choice.
2. State the three laws: read what you wrote, write what you read, and write twice.
   Prove them for one of your lenses.
3. Write the composition of two lenses.
4. Here is another definition. A lens is a function that, for every functor `f`, turns
   an `α → f α` into a `σ → f σ`. Write the lenses of question 1 with this type.
5. From such a lens, write the function that reads the part, and the one that changes
   it. You only have to choose `f`. You know both functors already.
6. Compose two of these lenses. Which operation do you need?
7. In question 4, replace "functor" by "applicative functor". Show that `traverse` has
   this type, for the elements of a container. What do the functions of question 5
   become?
8. Compose a lens and a traversal: change the ages of all the persons in a list. What
   does Lean need to accept it?
9. Write the conversions between the two definitions. Which comonad of Problem 21 do
   you see in `get` and `set`?

### Problem 25. \* `Profunctor`

1. Define a class for the types `p α β` that are contravariant in `α` and covariant in
   `β`. Write the instances for the functions, for `α → m β`, and for machines.
2. Write the instance for the functions `α → ω`, where the second argument isn't used.
3. Define `Strong`: a profunctor with the operation `first` of Problem 18.
4. Write a lens as a function from `p α α` to `p σ σ`, for every strong profunctor.
   Find the `p` that reads, and the one that changes.
5. Do the same with `left` of Problem 20, instead of `first`. What does this give access
   to?

### Theory 4

1. Draw all the classes of this sheet and of the previous ones, with an arrow from each
   class to those it extends.
2. For each class, find a type that has an instance of it, but of none of the classes
   that extend it.
3. Lean's library has very few of these classes, although it is easy to define them.
   Find reasons. Which ones would you add?

---

## To finish

1. For each class, write its operations and its laws from memory.
2. Which of these classes helped you write a shorter program? Which ones only gave a name
   to something you already did?
3. Choose one class and explain, with one example, to someone who writes C, why it is
   useful.
