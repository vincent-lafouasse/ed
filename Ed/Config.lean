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

def Config.parsePositional (args : List String) (cfg : Config) :
    Config :=
  args.foldl (λ cfg (str : String) => { cfg with infile := str }) cfg

public def Config.parse (args : List String) : Except ParseError Config :=
  go args {}
where go (args : List String) (cfg : Config) : Except ParseError Config := do
    match args with
    | [] => return cfg
    | "-s" :: rest => go rest { cfg with silent := true }
    | "-p" :: prompt :: rest => go rest { cfg with prompt }
    | ["-p"] => throw .expectedPrompt
    | "--" :: rest => pure <| parsePositional rest cfg
    | arg :: rest =>
      if let some '-' := arg.front? then throw (.unrecognisedOption arg)
      go rest { cfg with infile := arg }
