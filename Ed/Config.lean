module

public structure Config where
  terse : Bool

instance : Inhabited Config where
  default := {
    terse := false
    }

public inductive Config.ParseError where
  | unrecognisedOption (opt : String)
  | expectedPrompt

public def Config.parse (args : List String) : Config :=
  match args with
  | _ => default
