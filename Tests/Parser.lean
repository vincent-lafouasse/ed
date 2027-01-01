-- Written by Claude.

module

public import Base.Collections.ByteSlice
public import Tests.Infra.TestSuite
public import Tests.Ansi
public import Tests.Roadmap

open TestSuite

public def parserSuite [ToString α] [ToString β] (run : α → β) (table : List (α × β))
    (context : Option String := .none) : TestSuite α β where
  checker := {
    run
    report := λ case actual =>
      let expected := s!"{Ansi.dim "expected"}  {Ansi.green (toString case.expected)}"
      let actual := s!"{Ansi.dim "actual"}    {Ansi.red (toString actual)}"
      let context := context.map λ context => s!"{Ansi.dim "context"}   {context}"
      "\n    ".intercalate (s!"  {Ansi.bold case.name}" :: context.toList ++ [expected, actual])
  }
  cases := table.map λ (input, expected) => { name := s!"`{input}`", input, expected }

public def parserGroups [ToString α] [ToString β] (run : α → β)
    (groups : List (Group (List (α × β)))) (context : Option String := .none) :
    List (Group (TestSuite α β)) :=
  groups.map ((parserSuite run · context) <$> ·)

public def showBytes (bytes : ByteArray) : String :=
  (String.fromUTF8? bytes).getD (toString bytes)

public def withRest (parse : My.ByteSlice → Except ε (α × My.ByteSlice)) (input : String) :
    Except ε (α × String) :=
  (parse input.toUTF8).map λ (val, rest) => (val, showBytes rest.toByteArray)

public instance [ToString α] : ToString (α × String) where
  toString := λ (val, rest) =>
    if rest.isEmpty then toString val else s!"{val}, with `{rest}` left over"

public instance [ToString ε] [ToString α] : ToString (Except ε α) where
  toString result :=
    match result with
    | .ok val => toString val
    | .error err => s!"error: {err}"
