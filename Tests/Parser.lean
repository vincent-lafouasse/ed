-- Written by Claude.

module

public import Tests.Infra.TestSuite
public import Tests.Ansi
public import Tests.Roadmap

open TestSuite

public def parserSuite [ToString α] [ToString β] (run : α → β) (table : List (α × β)) :
    TestSuite α β where
  checker := {
    run
    report := λ case actual =>
      let expected := s!"{Ansi.dim "expected"}  {Ansi.green (toString case.expected)}"
      let actual := s!"{Ansi.dim "actual"}    {Ansi.red (toString actual)}"
      s!"  {Ansi.bold case.name}\n    {expected}\n    {actual}"
  }
  cases := table.map λ (input, expected) => { name := s!"`{input}`", input, expected }

public def parserGroups [ToString α] [ToString β] (run : α → β)
    (groups : List (Group (List (α × β)))) : List (Group (TestSuite α β)) :=
  groups.map (parserSuite run <$> ·)

public def withRest (parse : String.Slice → Except ε (α × String.Slice)) (input : String) :
    Except ε (α × String) :=
  (parse input.toSlice).map λ (val, rest) => (val, rest.toString)

public instance [ToString α] : ToString (α × String) where
  toString := λ (val, rest) =>
    if rest.isEmpty then toString val else s!"{val}, with `{rest}` left over"

public instance [ToString ε] [ToString α] : ToString (Except ε α) where
  toString result :=
    match result with
    | .ok val => toString val
    | .error err => s!"error: {err}"
