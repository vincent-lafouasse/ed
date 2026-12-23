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

partial def Config.parse_operands_iter (args : List String) (cfg : Config) :
    Except ParseError Config :=
  match args with
  | [] => pure cfg
  | s :: rest => parse_operands_iter rest { cfg with infile := s }

-- todo: can probably show termination since args.size decreases
public partial def Config.parse (args : List String) : Except ParseError Config :=
  go args {}
where go (args : List String) (cfg : Config) : Except ParseError Config :=
    match args with
    | [] => pure cfg
    | s :: rest =>
      match s with
      | "-s" => go rest { cfg with silent := true }
      | "-p" =>
        match args with
        | prompt :: rest => go rest { cfg with prompt }
        | [] => throw .expectedPrompt
      | "--" => parse_operands_iter rest cfg
      | _ =>
        if let some '-' := s.front? then throw (.unrecognisedOption s)
        else go rest { cfg with infile := s }
