-- Written by Claude.

module

public inductive Step
  | look | change | save
  | display | help | move | marks | undo
  | files | shell
  | regex | substitute | global | interactive
  | robustness
  deriving BEq

namespace Step

def all : List Step := [
  look, change, save,
  display, help, move, marks, undo,
  files, shell,
  regex, substitute, global, interactive,
  robustness]

public def name (step : Step) : String :=
  match step with
  | look => "look"
  | change => "change"
  | save => "save"
  | display => "display"
  | help => "help"
  | move => "move"
  | marks => "marks"
  | undo => "undo"
  | files => "files"
  | shell => "shell"
  | regex => "regex"
  | substitute => "substitute"
  | global => "global"
  | interactive => "interactive"
  | robustness => "robustness"

def goal (step : Step) : String :=
  match step with
  | look => "open a file and read it"
  | change => "type text in, delete it"
  | save => "write the file, warn about unsaved changes"
  | display => "n, l, z and print suffixes"
  | help => "h, H, P and error messages"
  | move => "j, m, t"
  | marks => "k and 'a"
  | undo => "u"
  | files => "f, e, E, r"
  | shell => "!, and commands instead of files"
  | regex => "regular expressions and searches"
  | substitute => "s"
  | global => "g, v"
  | interactive => "G, V"
  | robustness => "signals, terminals, failed writes"

def path (step : Step) : List Step :=
  match step with
  | look => [look]
  | change => [look, change]
  | save => [look, change, save]
  | shell => [look, change, save, files, shell]
  | substitute => [look, change, save, regex, substitute]
  | global => [look, change, save, regex, substitute, global]
  | interactive => [look, change, save, regex, substitute, global, interactive]
  | step => [look, change, save, step]

def position (step : Step) : Nat :=
  all.idxOf step

end Step

public inductive Priority
  | basic
  | compliance
  | beyondGnu
  deriving BEq

public structure Group (α : Type) where
  needs : List Step
  priority : Priority
  content : α

public instance : Functor Group where
  map f group := { group with content := f group.content }

namespace Group

public def basic (needs : List Step) (content : α) : Group α :=
  { needs, priority := .basic, content }

public def compliance (needs : List Step) (content : α) : Group α :=
  { needs, priority := .compliance, content }

public def beyondGnu (needs : List Step) (content : α) : Group α :=
  { needs, priority := .beyondGnu, content }

public def describe (group : Group α) : String :=
  let steps := ", ".intercalate (group.needs.map Step.name)
  match group.priority with
  | .basic => steps
  | .compliance => s!"{steps}; compliance"
  | .beyondGnu => s!"{steps}; beyond GNU ed"

def lastStep (group : Group α) : Nat :=
  group.needs.foldl (λ latest step => max latest step.position) 0

end Group

public structure Selection where
  ed : Option String := .none
  steps : List Step := []
  withCompliance : Bool := false

namespace Selection

public def parse (args : List String) : Except String Selection :=
  go args {}
where go (args : List String) (selection : Selection) : Except String Selection := do
  match args with
  | [] => return selection
  | "--ed" :: ed :: rest => go rest { selection with ed := .some ed }
  | ["--ed"] => throw "--ed needs a path"
  | "--compliance" :: rest => go rest { selection with withCompliance := true }
  | arg :: rest =>
    let .some step := Step.all.find? (·.name == arg)
      | throw s!"unknown step `{arg}`, expected one of: {", ".intercalate (Step.all.map Step.name)}"
    go rest { selection with steps := selection.steps ++ [step] }

def includes (selection : Selection) (group : Group α) : Bool :=
  let reached := selection.steps.flatMap Step.path
  selection.steps.isEmpty
    || (group.needs.all reached.contains
      && (selection.withCompliance || group.priority == .basic))

public def order (selection : Selection) (groups : List (Group α)) : List α :=
  let selected := groups.filter selection.includes
  let ranked (priority : Priority) : List (Group α) :=
    selected.filter (·.priority == priority)
      |>.mergeSort λ group group' => group.lastStep ≤ group'.lastStep
  [.basic, .compliance, .beyondGnu].flatMap ranked |>.map (·.content)

end Selection
