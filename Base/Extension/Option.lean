module

public import Base.Extension.Thunk

@[inline]
public def Option.okOr (err : ε) (opt : Option α) : Except ε α :=
  match opt with
  | .some val => pure val
  | .none => .error err

@[inline]
public def Option.okOrElse (g : Thunk ε) (opt : Option α) : Except ε α :=
  match opt with
  | .some val => pure val
  | .none => .error g.get
