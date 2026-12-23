module

import all Ed.Entry

public def Tests.Address.tests : List (String × Bool) :=
  [("parse '.' as current",
      match Address.parse ".".toSlice with
      | .ok (.current, rest) => rest.isEmpty
      | _ => false)]
