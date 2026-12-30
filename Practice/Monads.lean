module

namespace My

namespace P1

-- problem 1

-- 1.
def getFirstThirdFifthSeventhManual {α} (xs : List α) : Option (α × α × α × α ) :=
  match xs[0]? with
  | .none => .none
  | .some first =>
    match xs[2]? with
    | .none => .none
    | .some third =>
      match xs[4]? with
      | .none => .none
      | .some fifth =>
        match xs[6]? with
        | .none => .none
        | .some seventh => .some (first, third, fifth, seventh)

#guard getFirstThirdFifthSeventhManual ([] : List Nat) == .none
#guard getFirstThirdFifthSeventhManual [1, 2, 3] == .none
#guard getFirstThirdFifthSeventhManual [1, 2, 3, 4, 5, 6] == .none
#guard getFirstThirdFifthSeventhManual [1, 2, 3, 4, 5, 6, 7] == .some (1, 3, 5, 7)

-- 2.
-- try a fallible operation. if that worked, _and then_ (and only then), if
-- that worked, try the next one
-- ie bind

end P1

end My
