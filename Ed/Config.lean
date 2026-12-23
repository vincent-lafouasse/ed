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

partial def Config.parse_operands_iter (args : Subarray String) (cfg : Config) :
    Config :=
  match args.front? with
  | .none => cfg
  | .some arg => parse_operands_iter args.popFront { cfg with infile := arg }

-- todo: can probably show termination since args.size decreases
public partial def Config.parse (args : List String) : Except ParseError Config :=
  go args.toArray[*...*] {}
where go (args : Subarray String) (cfg : Config) : Except ParseError Config := do
    let some arg := args[0]? | return cfg
    let args := args.popFront
    match arg with
    | "-s" => go args.popFront { cfg with silent := true }
    | "-p" =>
      if let some prompt := args.front? then
        go args.popFront { cfg with prompt }
      else
        throw .expectedPrompt
    | "--" => pure <| parse_operands_iter args cfg
    | _ =>
      if let some '-' := arg.front? then throw (.unrecognisedOption arg)
      go args { cfg with infile := arg }
