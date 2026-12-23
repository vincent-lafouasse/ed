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

def Config.parse_operands_iter (args : List String) (cfg : Config) :
    Config :=
  args.foldl (λ cfg (str : String) => { cfg with infile := str }) cfg

def List.uncons? (l : List α) : Option (α × List α) :=
  match l with
  | val :: tail => pure (val, tail)
  | [] => none

-- todo: can probably show termination since args.size decreases
public partial def Config.parse (args : List String) : Except ParseError Config :=
  go args {}
where go (args : List String) (cfg : Config) : Except ParseError Config := do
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
