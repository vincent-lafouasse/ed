module

public structure Config where
  infile : Option System.FilePath := none
  prompt : Option String := none
  terse : Bool := false
  silent : Bool := false

public inductive Config.ParseError where
  | unrecognisedOption (opt : String)
  | expectedPrompt

public instance : ToString Config.ParseError where
  toString e :=
    match e with
    | .unrecognisedOption (opt : String) => s!"Unrecognised option: \"{opt}\""
    | .expectedPrompt => "Expected prompt but args ended"

def Subarray.front? (self : Subarray α) : Option α :=
  self[0]?

def Subarray.uncons? (self : Subarray α) : Option (α × Subarray α) :=
  self.front?.map λ val => (val, self.popFront)

partial def Subarray.foldl (f : α → β → α) (init : α) (as : Subarray β) : α :=
  match as.uncons? with
  | .some (val, rest) => foldl f (f init val) rest
  | .none => init

partial def Config.parse_operands_iter (args : Subarray String) (cfg : Config) :
    Config :=
  args.foldl (λ cfg (str : String) => { cfg with infile := str }) cfg

-- todo: can probably show termination since args.size decreases
public partial def Config.parse (args : List String) : Except ParseError Config :=
  go args.toArray[*...*] {}
where go (args : Subarray String) (cfg : Config) : Except ParseError Config := do
    let some (arg, args) := args.uncons? | return cfg
    match arg with
    | "-s" => go args { cfg with silent := true }
    | "-p" =>
      if let some (prompt, rest) := args.uncons? then
        go rest { cfg with prompt }
      else
        throw .expectedPrompt
    | "--" => pure <| parse_operands_iter args cfg
    | _ =>
      if let some '-' := arg.front? then throw (.unrecognisedOption arg)
      go args { cfg with infile := arg }
