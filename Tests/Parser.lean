module

public import Tests.Infra.TestSuite

open TestSuite

public def parserSuite [ToString β] (run : String → β) (table : List (String × β)) :
    TestSuite String β where
  checker :=
    { run
      report := λ case actual =>
        s!"FAIL {case.name}\n  expected: {case.expected}\n  actual:   {actual}" }
  cases := table.map λ (input, expected) => { name := input.quote, input, expected }

public def withRest (parse : String.Slice → Except ε (α × String.Slice)) (input : String) :
    Except ε (α × String) :=
  (parse input.toSlice).map λ (val, rest) => (val, rest.toString)

public instance [ToString α] : ToString (α × String) where
  toString := λ (val, rest) => s!"{val}, rest {rest.quote}"

public instance [ToString ε] [ToString α] : ToString (Except ε α) where
  toString result :=
    match result with
    | .ok val => toString val
    | .error err => s!"error: {err}"
