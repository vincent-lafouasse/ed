module

public structure Config where
  terse : Bool

instance : Inhabited Config where
  default := {
    terse := false
    }

public def Config.parse (args : List String) : Config :=
  match args with
  | _ => default
