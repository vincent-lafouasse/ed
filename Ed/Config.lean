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

partial def Config.parse_operands_iter (args : Array String) (i : Nat) (cfg : Config) :
    Except ParseError Config :=
  match args[i]? with
  | .none => pure cfg
  | .some arg => parse_operands_iter args (i + 1) { cfg with infile := arg }

-- todo: can probably show termination since args.size decreases
public partial def Config.parse (args : List String) : Except ParseError Config :=
  go args.toArray 0 {}
where go (args : Array String) (i : Nat) (cfg : Config) : Except ParseError Config := do
    let some arg := args[i]? | return cfg
    match arg with
    | "-s" => go args (i + 1) { cfg with silent := true }
    | "-p" =>
      if let some prompt := args[i + 1]? then
        go args (i + 2) { cfg with prompt }
      else
        throw .expectedPrompt
    | "--" =>
      parse_operands_iter args (i + 1) cfg
    | _ =>
      if let some '-' := arg.front? then
        throw (.unrecognisedOption arg)
      else
        go args (i + 1) { cfg with infile := arg }
