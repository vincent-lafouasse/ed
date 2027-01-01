module

public structure Config where
  file : Option System.FilePath := .none
  prompt : Option String := .none
  silent : Bool := false

public inductive Config.ParseError where
  | unrecognisedOption (opt : String)
  | expectedPrompt

public instance : ToString Config.ParseError where
  toString e :=
    match e with
    | .unrecognisedOption (opt : String) => s!"Unrecognised option: \"{opt}\""
    | .expectedPrompt => "Expected prompt but args ended"

def Config.parsePositional (args : List String) (cfg : Config) : Config :=
  args.foldl (λ cfg (str : String) => { cfg with file := .some str }) cfg

public def Config.parse (args : List String) : Except ParseError Config :=
  go args {}
where go (args : List String) (cfg : Config) : Except ParseError Config := do
  match args with
  | "-s" :: rest => go rest { cfg with silent := true }
  | "-p" :: prompt :: rest => go rest { cfg with prompt := .some prompt }
  | "-p" :: [] => throw .expectedPrompt
  | "--" :: rest => return parsePositional rest cfg
  | arg :: rest =>
    if let .some '-' := arg.front? then
      throw (.unrecognisedOption arg)
    else
      go rest { cfg with file := .some arg }
  | [] => return cfg
