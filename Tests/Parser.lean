module

public import Tests.Infra.TestSuite

open TestSuite

/-- Build a suite from a table of `(input, expected)`. Cases are named after their input. -/
public def parserSuite [Repr β] (run : String → β) (table : List (String × β)) :
    TestSuite String β where
  checker :=
    { run
      report := λ case actual =>
        s!"FAIL {case.name}\n  expected: {repr case.expected}\n  actual:   {repr actual}" }
  cases := table.map λ (input, expected) => { name := input.quote, input, expected }

/-- Run a parser that returns its unparsed rest, with the rest as a `String`. -/
public def withRest (parse : String.Slice → Except ε (α × String.Slice)) (input : String) :
    Except ε (α × String) :=
  (parse input.toSlice).map λ (val, rest) => (val, rest.toString)
