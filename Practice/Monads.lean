module

namespace My

inductive Maybe (α : Type)
  | just : α → Maybe α
  | nothing : Maybe α

def tryGet {α} (xs : List α) (i : Nat) : Maybe α :=
  if in_bounds : i < xs.length then
    .just (xs[i]'in_bounds)
  else
    .nothing

namespace P1

-- problem 1

-- 1.
def getFirstThirdFifthSeventhManual {α} (xs : List α) : Maybe (α × α × α × α) :=
  match tryGet xs 0 with
  | .nothing => .nothing
  | .just first =>
    match tryGet xs 2 with
    | .nothing => .nothing
    | .just third =>
      match tryGet xs 4 with
      | .nothing => .nothing
      | .just fifth =>
        match tryGet xs 6 with
        | .nothing => .nothing
        | .just seventh => .just (first, third, fifth, seventh)


deriving instance BEq for Maybe
#synth BEq (Maybe Nat)
#print instBEqMaybe

#guard getFirstThirdFifthSeventhManual ([] : List Nat) == .nothing
#guard getFirstThirdFifthSeventhManual [1, 2, 3] == .nothing
#guard getFirstThirdFifthSeventhManual [1, 2, 3, 4, 5, 6] == .nothing
#guard getFirstThirdFifthSeventhManual [1, 2, 3, 4, 5, 6, 7] == .just (1, 3, 5, 7)

-- 2.
-- try a fallible operation. if that worked, _and then_ (and only then), if
-- that worked, try the next one
-- ie bind

-- 3.
def Maybe.andThen {α} (maybe : Maybe α) (fallible : α → Maybe α) : Maybe α :=
  match maybe with
  | .just x => fallible x
  | .nothing => .nothing

end P1

end My
