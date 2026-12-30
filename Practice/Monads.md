# Monads, as exercises

Parts 1 to 6 follow chapter 4 of *Functional Programming in Lean*; Part 7 and the
"Without code" sections go further:
<https://lean-lang.org/functional_programming_in_lean/Monads/>

**Rules.** Everything is described in words; the names and the types are yours to
choose. Work in your own namespace and define your own version of each type and
of the type class, since the standard library already has most of them. "Show"
means a proof, in Lean when you can and on paper otherwise. "Predict" means
write your answer down *before* running anything. Starred questions are harder,
and nothing later depends on them.

---

## Part 1. Four chores

Each problem here starts with something tedious. Do the tedious version first,
honestly. The point is to feel what repeats.

### Problem 1. Lookups that may fail

1. Write a function that takes a list and returns its first, third, fifth and
   seventh elements together, or nothing at all if any of them is missing. Use
   only pattern matching.
2. Cover the parts of your answer that are specific to *this* function. What is
   left, and how many times does it appear?
3. Extract what is left into one helper. What must its second argument be, for
   the helper to know nothing about lists, positions or tuples?
4. Rewrite question 1 with it. Then give the helper an infix operator, and pick
   its associativity and precedence so that a chain of lookups needs no
   parentheses. Would the other associativity have worked? Why?

### Problem 2. Failures that explain themselves

1. Design a type for a computation that gives either a result or an error, where
   the type of errors is up to the user.
2. Write a lookup that, on failure, says which position was asked for and what
   the last valid one was. What does yours say about the empty list? Is it true?
3. Redo Problem 1 with this type: the tedious version, the helper, the short
   version.
4. Put your two helpers side by side. What differs? Could one be obtained from
   the other?
5. When two lookups in the chain would both fail, which error do you get? Which
   line of your helper decided that? Could you write a helper of the same type
   that reports both?

### Problem 3. Keeping a record

1. In a single traversal, compute the sum of a list of integers together with
   the list of the even ones, in order.
2. Do the same on a binary tree: the sum of its nodes, and the list of nodes in
   the order they were visited (left, node, right).
3. In both, separate what concerns the sum from what concerns the record.
   Introduce a type for "a value, along with what was recorded on the way", and
   a helper that chains two such computations.
4. You now need two small operations besides the helper: one that records
   something, and one that records nothing. What does the first one return? What
   does the second one have in common with the end of your chains in Problems 1
   and 2?
5. Rewrite questions 1 and 2 with these three tools.
6. Turn the tree traversal into a right-to-left one. How much did you change?

### Problem 4. A counter without a variable

Number the nodes of a binary tree from zero, in the order left, node, right,
keeping the shape of the tree. With a mutable counter, this is trivial. You have
no mutable counter.

1. Write it anyway, with a recursive helper. What does the helper have to
   receive, and what does it have to give back, that the final answer doesn't
   need?
2. Find the bug you would get by using the wrong counter for the right subtree.
   Would the types have caught it?
3. Give a type to "a computation that uses a variable of type σ and produces a
   value of type α".
4. Define, for this type: reading the variable, overwriting it, producing a
   value without touching it, and chaining two computations. For each of the
   first three, is there more than one function with the right type?
5. Rewrite the numbering without the counter ever being mentioned as an argument.
   Where did the bug of question 2 go?

### Problem 5. Stepping back

1. List, for the four types above, the chaining operation and the "do nothing"
   operation. Write their types in one common form.
2. For each type, what is left once those two are removed? Say in one sentence
   what those remaining operations are *for*.

---

## Part 2. One interface

### Problem 6. The class

1. Define a type class for the common form of Problem 5. What kind of thing is it
   a class *of*? Your record, error and variable types each take two type
   arguments: which one must be fixed, and what does that forbid a program from
   doing halfway through?
2. Give the four instances.
3. Rewrite the first-third-fifth-seventh function once, for every instance. What
   does it need as an extra argument, and why can't the interface provide it?
4. Write a version of `map` on lists for functions whose result lives in any
   instance.
5. Using it with your variable type, and one small well-chosen function, turn the
   list 1, 2, 3, 4, 5 into 0, 1, 3, 6, 10, with 15 as the final value of the
   variable.
6. With the same `map`, use your record type to collect the even numbers of a
   list while returning the list unchanged.
7. Write the analogue of question 4 for binary trees, visiting each node *before*
   its subtrees. The tree you build still has the node in the middle. Design a
   test that would fail if you had visited it in the wrong order.

### Problem 7. Doing nothing, carefully

1. Find the instance for which your `map` of Problem 6 is just the ordinary
   `map`. What are its two operations?
2. Use it. Lean will probably complain: what is it unable to guess, and why was
   it able to guess it in the other cases?

### Problem 8. The laws

An instance is expected to satisfy three laws. In words:

- starting with "do nothing but produce v", then continuing with f, is just f
  applied to v;
- finishing with "do nothing but produce the result" changes nothing;
- when chaining three steps, it doesn't matter which two are grouped first.

1. State them formally. In the third, the two sides don't have the same shape:
   what has to be repackaged, and why?
2. Show all three for each of your four instances and that of Problem 7. Before
   each one, predict whether it will need a case analysis, a fact about lists, or
   nothing at all.
3. Here are some impostors. All of them have the right types. For each, find out
   exactly which laws fail, with a counterexample, and show the ones that hold.
   - For computations that may fail: chaining always fails.
   - For records: chaining puts the second record *before* the first.
   - For the variable: chaining gives the second step the *original* value of the
     variable, not the one the first step left.
4. One of these impostors isn't one. What kind of program does it describe?
5. \* Suppose records were combined by some arbitrary operation instead of by
   concatenating lists, starting from some arbitrary element. What exactly do you
   need to know about the operation and the element for the three laws to hold?
   You have met this structure before.

---

### Without code, 1

1. From "do nothing" and chaining alone, recover `map`. Show that it respects
   identity and composition, using only the three laws. Which law did each one
   need?
2. For each of your types, can you always get a value of type α out of a
   computation that produces an α? When you can't, what is missing? When you can
   only with some help, what is the help?
3. Take two steps that don't use each other's results. For which types can you
   swap them without anyone noticing? For records, what would have to be true of
   the way they are combined?
4. Let the variable be a boolean. How many programs are there, in all, that use
   it and produce a boolean? How many of those never modify it? Which type from
   Part 3 do these last ones remind you of, once you get there?
5. In the type of the chaining operation, the second argument is a function. What
   would you lose if it were just a second computation? Give a program that you
   could no longer write.
6. Someone says: "a monad is a container with something inside". For which of your
   types is that a fair picture? For which does it mislead, and how would you
   correct it?

---

## Part 3. An evaluator that doesn't know what it does

### Problem 9. Arithmetic

1. Define a type of arithmetic expressions: integer constants, and binary
   operators applied to two expressions. Make the set of operators a parameter of
   the type.
2. Take addition, subtraction, multiplication and division as operators. Build
   the expression 14 / (45 − 5 × 9).
3. Ask Lean for 14 divided by 0, on integers. Now say why the evaluator has to do
   something about it itself.
4. Write an evaluator that gives nothing when a division by zero occurs. Keep
   "evaluate both sides" and "apply the operator" in separate functions.
5. Change it so that it says what was being divided. Count the lines you had to
   touch.
6. You now have two evaluators. Merge them. Do it in two steps: first make
   whatever differs an argument, then look at what you're passing and shrink it
   until the two versions share everything they can.
7. After step 6, can your evaluator itself fail? What in its type tells you?

### Problem 10. Room for more

Division is the only troublemaker, but the type of operators doesn't say so.

1. Redesign the operators: three that are always there, plus room for "special"
   ones of a type chosen by the user. Adapt the evaluator, which should now
   receive the meaning of the special operators.
2. Recover both evaluators of Problem 9.
3. Choose the type of special operators so that there are *none*, in a way Lean
   can check. You still owe the evaluator a meaning for them: write it. For which
   instances does it work?
4. Evaluate 5 + (−14) with no effects of any kind.

### Problem 11. Every possible answer

Add a special operator `choose`, which returns one of its two arguments, without
saying which. An expression no longer has a value, but a collection of them, and
a division by zero just removes a possibility.

1. By hand, give all the results of:
   - 1 + choose(2, 5)
   - 1 + 2 / 0
   - 90 / (choose(−5, 5) + 5)
   - choose(1, 2) − choose(1, 2)
2. Did you find one zero, two zeros, or only zeros in the last one? Which reading
   of `choose` does each answer correspond to?
3. Lists could hold the results, but they compute everything even if you want
   only the first one. Design a type of results in which the *rest* is only
   computed on demand. Lean is strict: what do you store in place of the rest?
4. Write: the collection with a single result, the union of two collections, the
   conversion from a list, taking the first n results as a list, and taking them
   all.
5. Chaining: the first step gives several results, and the second step gives
   several results *for each of them*. Write the instance.
6. Plug it into the evaluator of Problem 10, which you aren't allowed to change,
   and check question 1.
7. Can a collection of this type be infinite? What in its definition decides that?
8. \* Show the three laws. You will want lemmas about union; find out which ones
   by getting stuck.

### Problem 12. Searching

1. Using the type of Problem 11, find all the ways to pick numbers from a list so
   that they add up to a given goal. Each number is used at most once. For each
   one, there are two worlds.
2. With the numbers 1 to 10 and the goal 15, you should find 20 ways. With 1 to 5
   and the goal 5, you should find 3.
3. Now a large case: twenty times the number 1, with the goal 10. Predict how
   long the *first* result takes compared with *all* of them. Measure both.
4. Explain what you measured. "On demand" is a promise: go through your
   functions one by one, and find who breaks it.
5. Fix it, so that the first result comes at once. Which functions had to change
   type?

### Problem 13. Operators from the outside

Let users bring their own operators, identified by name. The evaluator receives
a table from names to functions on two integers.

1. What is the obvious way to give the table to the evaluator, and what would it
   do to every recursive call?
2. You can't change the evaluator. So the table has to be hidden in the *result*.
   What is the value of an expression, before you know the table?
3. Give this type an instance. For chaining, write down what you have and what
   you want, and let the types drive. Then explain what you wrote in one
   sentence, without mentioning types.
4. Write the operation that gives access to the table, then the meaning of a
   named operator. An unknown name gives 0.
5. Evaluate max(5 + 4, 3 × 2), with a table that contains the maximum and the
   remainder.
6. Show the three laws.
7. Compare with the variable of Problem 4. Which programs can you write with one
   and not with the other? Translate the weaker one into the stronger one, and
   say what it means for that translation to respect chaining.

### Problem 14. Two effects at once

Let the special operators be either division or a name from the table.

1. An unknown operator shouldn't give 0. Design a type for computations that have
   access to a table *and* may fail, once with "nothing" and once with an error.
   Give the instances and show the laws.
2. Evaluate one expression that succeeds, one that uses an unknown name, and one
   that divides by zero. Make the last two distinguishable.
3. Now combine a *variable* with failure. There are two sensible types. Find
   both, and give both instances.
4. Write one program that tells them apart. What is the difference, in terms of
   what is left after a failure?
5. For each, describe a real program that wants that one and not the other.
6. In question 1, was there also a choice? Why, or why not?

### Problem 15. A witness

1. Make tracing a special operator: any of the three basic operators can be
   marked "traced", and evaluating it records the operator and its two arguments.
   A traced operator must not itself contain special operators; make that
   impossible, not just forbidden.
2. Evaluate (1 + 2) × (3 − 4), with everything traced. Predict the record,
   including its order, then check. The value should be −3.
3. What decides that order? Change the order of the trace without touching the
   traced operator's meaning.

---

### Without code, 2

1. Your evaluator works for *any* instance. What can you say about what it does
   to an expression without special operators, whatever the instance? Is it an
   opinion, or could you prove it?
2. A function works for any instance and takes no other argument than a list. Why
   can't it fail, record anything, or read a table, even when used with a type
   that can?
3. `choose` turned a division by zero from an accident into something useful.
   What changed: the program, or its meaning? Where in your code is the meaning?
4. A function from A to collections of B can also be seen as a relation between A
   and B. What is chaining, then? What is "do nothing"? Restate the three laws in
   that language.
5. Problem 14 combined two effects by hand. Given any two instances, can you
   always build one for the first type wrapped around the second? Try to write
   the chaining operation in general, and describe precisely where you get stuck.

---

## Part 4. Notation

`do` only works with Lean's own `Monad` class. From here on, give your types
instances of that one.

### Problem 16. Taking `do` apart

1. `do` notation is only a translation. By experiment, find out what each of
   these becomes: a block with one expression; a line that binds a result with an
   arrow; a line that is just an action; a line that defines a value with no
   arrow.
2. For a line that is just an action, what type must its result have? What
   happens if it has another one?
3. Rewrite the tree numbering, your monadic `map`, and the evaluator with `do`.
4. Take any of them, and translate it back by hand, without looking at the
   original.
5. State the three laws of Problem 8 as three pairs of `do` blocks. Which one is
   the reason you can move lines out into a separate function without thinking?

### Problem 17. Arrows inside expressions

An arrow can also be written directly inside an expression, in parentheses.

1. Rewrite the first-third-fifth-seventh function and the evaluator this way, each
   in a single line after the `do`.
2. The tree numbering now needs three effects in one expression. In what order do
   they happen? How would you prove it with Problem 15's idea?
3. Consider a boolean "and" whose left side is false, and whose right side is an
   action in parentheses that prints something, then gives true. Predict whether
   it prints. Try it, then explain it with what you found in Problem 16.
4. Try the same with an `if` expression, with such an action in each branch. What
   does Lean do, and what would have gone wrong if it hadn't?

---

## Part 5. The real world

### Problem 18. Opening `IO`

1. Ask Lean to print the definition of `IO`, then the definition of what you see,
   and so on until you reach the bottom. At each level, say what was added.
2. You have already built this type. In which problem? Of the two versions you
   found there, which one did Lean choose? Why is it the only one that makes
   sense for the real world?
3. Before printing them, predict the "do nothing" and the chaining operations of
   the bottom type. Then compare.
4. What is the variable, here? It obviously can't contain the world. What does it
   do, then, and what could go wrong if a program were able to use the same one
   twice?
5. A function that returns an `IO` action, but whose result you never chain with
   anything: does it do anything? Predict, then try it.

---

### Without code, 3

1. Give a name to an action that reads a line, then use that name twice. Compare
   with running it once, and using its result twice. Why is replacing a name by its
   definition still always valid?
2. "Lean is pure, but it can print." Resolve the contradiction in two sentences.
3. There is no safe function that turns an `IO` computation into its result. If
   someone gave you one, which reasoning about programs would stop being valid?

---

## Part 6. Small conveniences

### Problem 19. Patterns that share a result

Several patterns can share the same right-hand side.

1. Write a function that takes a value which is either on the left or on the
   right, with the same type on both sides, and forgets the side.
2. Now give the two sides different types, both printable, and write a function
   that describes the value, still with a single right-hand side. Why is this
   allowed, when the variable has no single type?
3. Define a global string. Then write two patterns that share a right-hand side,
   in which only the first one binds a variable with the same name as the global,
   and return that name. Predict what you get in each case.
4. Give the rule that explains questions 2 and 3 at once.

---

## Part 7. Beyond the book

### Problem 20. Two other ways to say it

1. Take a computation whose result is itself a computation. Write the function
   that flattens it into one, for each of your types, and say in words what it
   does each time.
2. Show that `map` and flattening together are worth exactly as much as chaining:
   define each from the other.
3. Take two functions that each return a computation, where the result of one is
   the argument of the other. Define their composition.
4. Rewrite the three laws with this composition. What do they say now? Compare
   with how ugly the third was in Problem 8.
5. Translate the three laws in terms of `map`, flattening and "do nothing". One of
   them is about three nested levels: draw it.

### Problem 21. All the errors at once

In Problem 2, you were asked whether a chain could report two errors.

1. Take computations whose errors are lists of messages. Write a function that
   takes two of them and gives the pair of results, or *all* the messages.
2. Use it to check a form with a name, an age and an email, reporting every
   mistake at once.
3. Now write a `map` on lists that reports every error in the list. Which
   operations did you use?
4. Pairing can also be written with chaining. Write it that way. Is it the same
   function?
5. \* Show that there is *no* chaining operation, lawful or not, from which you
   could get the pairing of question 1. Problem 10 contains the tool.
6. So some types combine computations, but can't chain them. In one sentence,
   what does chaining let the second step do that pairing doesn't? What do you
   gain by giving it up?

### Problem 22. Weighted worlds

1. Modify the collections of Part 3 so that each result has a probability. Plain
   lists will do. What are "do nothing" and chaining? What does chaining do to the
   probabilities, and what is that called in a probability course?
2. Roll two dice, and get the probability that they add up to 7. You should find
   1/6.
3. A car is behind one of three doors. You pick one. The host, who knows, opens
   another one with no car behind it, and offers you to switch. Write the game as
   a program, and compute both strategies. You should find 1/3 and 2/3.
4. This time the host has forgotten where the car is, and opens one of the other
   two doors at random. It happens to have no car behind it. Predict whether
   switching still helps, then compute it. What did you have to add?
5. When the same result appears twice, do you merge the two? Does it matter for
   the laws? What equality are you using when you answer?

### Problem 23. The rest of the program

A value of type α can be replaced by something that, whenever it is told what you
want to do with an α, gives you the outcome.

1. Fix a type for outcomes, and write the type of such things.
2. Give the instance. There is almost no choice: let the types drive. Then show
   the three laws. Why was that so easy?
3. Use it with the evaluator of Problem 10. Give division a meaning that, on a
   zero, abandons the *whole* evaluation at once. Where did the remaining work go?
4. Recover, as special cases, computations that may fail, and the search of
   Problem 11. What did you choose as outcomes?
5. Show how to turn a computation from *any* instance into one of these, and back.
   What does going there and back do to a chain grouped to the left?
6. What control structure from an ordinary language is question 3?

### Problem 24. Programs you can read

So far, a program *was* its effect. Here, it is a description that someone else
will carry out.

1. Consider two requests: asking for a line of text, and showing one. The type of
   the answer isn't the same for both. Express "the type of the answer to this
   request" in Lean.
2. Define the type of programs that are either finished with a result, or make a
   request and know how to go on *once they have the answer*. What must the type
   of "how to go on" depend on?
3. Give the instance, and show the three laws. What kind of proof is it, compared
   with those of Problem 8? Why?
4. Write a small conversation: ask for two names, then greet both.
5. Carry it out twice: once for real, and once with no effects at all, from a list
   of prepared answers, collecting what would have been shown. What happens when
   the prepared answers run out?
6. State a property of your conversation that holds for all answers, and prove it
   with the second version. Could you have done it with the first?
7. Which of your earlier types can be described this way, with well-chosen
   requests? What are the requests of a variable? What does "carrying out" mean
   then?

### Problem 25. \* Closing the loop

1. A reader of text takes what remains to be read, and either fails, or gives a
   result along with what remains afterwards. Which two effects are these? Which
   of the two combinations from Problem 14 is it? What would the other one be good
   for?
2. Give the instance, and the small pieces: one character satisfying a condition,
   one thing or else another, and as many as possible of something. How do you
   convince Lean that the last one ends?
3. Read an integer, then an arithmetic expression with the usual priorities and
   parentheses, into the type of Problem 9. Check that 10 − 3 − 2 gives 5. If it
   gave 9, what went wrong?
4. Evaluate what you read, with three different instances.
5. Write the function that prints an expression. State precisely what it should
   mean for reading and printing to be inverses. In which direction is it false?

### Without code, 4

1. Sort all the types of this sheet by what a step can learn from the previous
   ones, and what it can prevent from happening.
2. Is every polymorphic type that has a `map` a monad? Problem 21 is tempting,
   but doesn't answer this: why? Look for a type where you can't even write "do
   nothing".
3. In Problem 23, you turned any computation into something with a trivial
   instance. Where did the difficulty go?
4. "Monads are how pure languages do side effects." List what is wrong with that
   sentence, now that you have built a dozen of them.

---

## To finish

1. Without looking back, write down the interface and its three laws.
2. For each type you built, complete the sentence: "a program that may…".
3. Pick an effect from a language you know that isn't in this sheet. Find its
   type, its instance, and check the laws. If they fail, find out what the failure
   says about the effect.
