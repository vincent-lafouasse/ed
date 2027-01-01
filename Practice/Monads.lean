module

import Base.Order
import Base.Nat

namespace My

public class Bind' (m : Type → Type) where
  bind {α β} : m α → (α → m β) → m β

infixl:55 " >>=' " => Bind'.bind

public inductive Maybe (α : Type)
  | just : α → Maybe α
  | nothing : Maybe α

def _root_.List.tryGet {α} (xs : List α) (i : Nat) : Maybe α :=
  if in_bounds : i < xs.length then
    .just (xs[i]'in_bounds)
  else
    .nothing

-- i prefer `matches` but sure
instance {α} [BEq α] : BEq (Maybe α) where
  beq m1 m2 :=
    match m1, m2 with
    | .just x1, .just x2 => x1 == x2
    | .nothing, .nothing => true
    | _, _ => false

-- problem 1 ------------------------------------------------------------------

-- 1.
def getFirstThirdFifthSeventhManual {α} (xs : List α) : Maybe (α × α × α × α) :=
  match xs.tryGet 0 with
  | .nothing => .nothing
  | .just first =>
    match xs.tryGet 2 with
    | .nothing => .nothing
    | .just third =>
      match xs.tryGet 4 with
      | .nothing => .nothing
      | .just fifth =>
        match xs.tryGet 6 with
        | .nothing => .nothing
        | .just seventh => .just (first, third, fifth, seventh)

#guard getFirstThirdFifthSeventhManual ([] : List Nat) matches .nothing
#guard getFirstThirdFifthSeventhManual [1, 2, 3] matches .nothing
#guard getFirstThirdFifthSeventhManual [1, 2, 3, 4, 5, 6] matches .nothing
#guard getFirstThirdFifthSeventhManual [1, 2, 3, 4, 5, 6, 7] matches .just (1, 3, 5, 7)

-- 2.
-- try a fallible operation. if that worked, _and then_ (and only then), if
-- that worked, try the next one
-- ie bind
--
-- correction: what i described is HAndThen (or maybe Seq, i'm not sure), i
-- only described the sequencing
-- bind is sequencing WITH data dependence from the first step.

-- 3.
public def Maybe.andThen {α} {β} (maybe : Maybe α) (fallible : α → Maybe β) : Maybe β :=
  match maybe with
  | .just x => fallible x
  | .nothing => .nothing

def get1357Cool {α} (xs : List α) : Maybe (α × α × α × α) :=
  xs.tryGet 0
    |>.andThen λ first => xs.tryGet 2
      |>.andThen λ third => xs.tryGet 4
        |>.andThen λ fifth => xs.tryGet 6
          |>.andThen λ seventh => .just (first, third, fifth, seventh)

#guard get1357Cool ([] : List Nat) matches .nothing
#guard get1357Cool [1, 2, 3] matches .nothing
#guard get1357Cool [1, 2, 3, 4, 5, 6] matches .nothing
#guard get1357Cool [1, 2, 3, 4, 5, 6, 7] matches .just (1, 3, 5, 7)

def get1357Test {α} (xs : List α) : Option (α × α × α × α) :=
  xs[0]?
    >>= λ first => xs[2]?
      >>= λ third => xs[4]?
        >>= λ fifth => xs[6]?
          >>= λ seventh => .some (first, third, fifth, seventh)

-- note on associativity: only left associativity makes sense
-- m >>= f >>= g has to be (m >>= f) >>= g
-- m >>= (f >>= g) doesn't make sense
-- but m >>= (f >=> g) does

-- will probably have to make my own Bind typeclass when i'll have other monads
infixl:55 " >>=' " => _root_.My.Maybe.andThen

-- this doesn't actually need any specific associativity because no binds are
-- never side by side: they are nested
def get1357Coolest {α} (xs : List α) : Maybe (α × α × α × α) :=
  xs.tryGet 0
    >>=' λ first => xs.tryGet 2
      >>=' λ third => xs.tryGet 4
        >>=' λ fifth => xs.tryGet 6
          >>=' λ seventh => .just (first, third, fifth, seventh)

#guard get1357Coolest ([] : List Nat) matches .nothing
#guard get1357Coolest [1, 2, 3] matches .nothing
#guard get1357Coolest [1, 2, 3, 4, 5, 6] matches .nothing
#guard get1357Coolest [1, 2, 3, 4, 5, 6, 7] matches .just (1, 3, 5, 7)

def follow (xs : List Nat) : Maybe Nat :=
  .just 0
    >>=' xs.tryGet
    >>=' xs.tryGet
    >>=' xs.tryGet
    >>=' xs.tryGet

-- this would break under right assoc because `m >>= f >>= g`
-- would be `m >>= (f >>= g)` which makes no sense

#guard follow [2, 0, 3, 1] matches .just 0

-- problem 2 ------------------------------------------------------------------

public inductive Result (ε : Type) (α : Type)
  | ok (val : α)
  | err (err : ε)

instance {ε α} [BEq ε] [BEq α] : BEq (Result ε α) where
  beq e1 e2 :=
    match e1, e2 with
    | .ok val1, .ok val2 => val1 == val2
    | .err err1, .err err2 => err1 == err2
    | _, _ => false

-- i refuse to use String as an error type
structure AccessFailure where
  requested : Nat
  actualSize : Nat
  wellFormed : actualSize ≤ requested

def AccessFailure.mk' {requested actualSize : Nat} (wellFormed : actualSize ≤ requested) : AccessFailure :=
  { requested, actualSize, wellFormed }

instance : ToString AccessFailure where
  toString err :=
    s!"Cannot access index {err.requested} on collection of size {err.actualSize}"

@[inline]
public def Maybe.okOr (err : ε) (opt : Maybe α) : Result ε α :=
  match opt with
  | .just val => .ok val
  | .nothing => .err err

@[inline]
public def Maybe.okOrElse (g : Thunk ε) (opt : Maybe α) : Result ε α :=
  match opt with
  | .just val => .ok val
  | .nothing => .err g.get

-- eh maybe later
theorem tryGet_fails_if_out_of_bounds {α} {xs : List α} {i : Nat} : (xs.tryGet i) matches .nothing ↔ i >= xs.length := by
  apply Iff.intro
  · intro tryGetFailed
    sorry
  · intro outOfBounds
    sorry

-- small amount of duplication but i'll live
def _root_.List.tryGetResult {α} (xs : List α) (i : Nat) : Result AccessFailure α :=
  if in_bounds : i < xs.length then
    .ok (xs[i]'in_bounds)
  else
    have outOfBounds : xs.length ≤ i := le_of_not_lt in_bounds
    .err (AccessFailure.mk' outOfBounds)

#guard ([] : List Nat).tryGetResult 0 matches .err {requested := 0, actualSize := 0, ..}
#guard [1, 2, 3].tryGetResult 0 matches .ok 1
#guard [1, 2, 3].tryGetResult 2 matches .ok 3
#guard [1, 2, 3].tryGetResult 3 matches .err {requested := 3, actualSize := 3, ..}
#guard [1, 2, 3].tryGetResult 7 matches .err {requested := 7, actualSize := 3, ..}

end My
