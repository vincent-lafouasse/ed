module

public structure Config where
  infile : Option System.FilePath
  prompt : Option String
  terse : Bool
  silent : Bool

instance : Inhabited Config where
  default := {
    infile := none
    prompt := none
    terse := false
    silent := false
    }

public inductive Config.ParseError where
  | unrecognisedOption (opt : String)
  | expectedPrompt

public instance : ToString Config.ParseError where
  toString e := match e with
  | .unrecognisedOption (opt : String) => s!"Unrecognised option: \"{opt}\""
  | .expectedPrompt => "Expected prompt but args ended"

public def Config.parse (args : List String) : Except ParseError Config :=
  match args with
  | _ => pure default
