module

import Base.Order
import Base.Nat

namespace My

public class Pure' (m : Type → Type) where
  pure' {α} : α → m α

export Pure' (pure')

public class Bind' (m : Type → Type) where
  bind' {α β} : m α → (α → m β) → m β

infixl:55 " >>=' " => Bind'.bind'

public class Monad' (m : Type → Type) extends Pure' m, Bind' m where

public inductive Maybe (α : Type)
  | just : α → Maybe α
  | nothing : Maybe α

def Maybe.bind' {α β} (maybe : Maybe α) (fallible : α → Maybe β) :=
    match maybe with
    | .just x => fallible x
    | .nothing => .nothing

instance : Monad' Maybe where
  bind' := Maybe.bind'
  pure' := Maybe.just

def _root_.List.tryGet {α} (xs : List α) (i : Nat) : Maybe α :=
  if in_bounds : i < xs.length then
    .just (xs[i]'in_bounds)
  else
    .nothing

public inductive Result (ε : Type) (α : Type)
  | ok (val : α)
  | err (err : ε)

def Result.bind' {α β ε} (res : Result ε α) (fallible : α → Result ε β) :=
    match res with
    | .ok x => fallible x
    | .err e => .err e

instance {ε} : Monad' (Result ε) where
  bind' := Result.bind'
  pure' := Result.ok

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

def get1357Cool {α} (xs : List α) : Maybe (α × α × α × α) :=
  xs.tryGet 0
    |>.bind' λ first => xs.tryGet 2
      |>.bind' λ third => xs.tryGet 4
        |>.bind' λ fifth => xs.tryGet 6
          |>.bind' λ seventh => .just (first, third, fifth, seventh)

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

def get1357ResBoring {α} (xs : List α) : Result AccessFailure (α × α × α × α) :=
  match xs.tryGetResult 0 with
  | .err e => .err e
  | .ok first =>
    match xs.tryGetResult 2 with
    | .err e => .err e
    | .ok third =>
      match xs.tryGetResult 4 with
      | .err e => .err e
      | .ok fifth =>
        match xs.tryGetResult 6 with
        | .err e => .err e
        | .ok seventh => .ok (first, third, fifth, seventh)

def get1357ResultBind {α} (xs : List α) : Result AccessFailure (α × α × α × α) :=
  xs.tryGetResult 0
    >>=' λ first => xs.tryGetResult 2
      >>=' λ third => xs.tryGetResult 4
        >>=' λ fifth => xs.tryGetResult 6
          >>=' λ seventh => .ok (first, third, fifth, seventh)

-- if 3 and 5 are missing, the 5 check never runs because bind short circuits after the 3 failure

#guard get1357ResultBind [1] matches .err {requested := 2, actualSize := 1, ..}

-- problem 3 ------------------------------------------------------------------

def sumAndFilterEvens (xs : List Nat) : Nat × List Nat :=
  let (sum, evens) := go xs 0 ∅
  (sum, List.reverse evens)
where go xs sumAcc evensAcc :=
  match xs with
  | [] => (sumAcc, evensAcc)
  | val :: rest =>
    let evensAcc := if val % 2 == 0 then List.cons val evensAcc else evensAcc
    go rest (sumAcc + val) evensAcc

#guard sumAndFilterEvens [] matches (0, [])
#guard sumAndFilterEvens [3] matches (3, [])
#guard sumAndFilterEvens [4] matches (4, [4])
#guard sumAndFilterEvens [0] matches (0, [0])
#guard sumAndFilterEvens [1, 3, 5] matches (9, [])
#guard sumAndFilterEvens [1, 2, 3, 4, 5, 6] matches (21, [2, 4, 6])
#guard sumAndFilterEvens [6, 1, 2, 2, 4] matches (15, [6, 2, 2, 4])

inductive Tree (α : Type)
  | nil
  | branch (val : α) (left right : Tree α)

def Tree.sum (tree : Tree Nat) : Nat :=
  match tree with
  | .nil => 0
  | .branch val left right => val + left.sum + right.sum

def null : Tree Nat := Tree.nil
def t1 : Tree Nat := Tree.branch 3 null null
def t2 : Tree Nat := Tree.branch 4 t1 null
def t3 : Tree Nat := Tree.branch 5 t1 t2

#guard null.sum == 0
#guard t1.sum == 3
#guard t2.sum == 7
#guard t3.sum == 15

def Tree.size {α} (tree : Tree α) : Nat :=
  match tree with
  | .nil => 0
  | .branch _ left right => 1 + left.size + right.size

#guard null.size == 0
#guard t1.size == 1
#guard t2.size == 2
#guard t3.size == 4

def Tree.height {α} (tree : Tree α) : Nat :=
  match tree with
  | .nil => 0
  | .branch _ left right => 1 + max left.height right.height

#guard null.height == 0
#guard t1.height == 1
#guard t2.height == 2
#guard t3.height == 3

def Tree.contains {α} [BEq α] (tree : Tree α) (wanted : α) : Bool :=
  match tree with
  | .nil => false
  | .branch val left right => val == wanted || left.contains wanted || right.contains wanted

#guard !null.contains 3
#guard t3.contains 5
#guard t2.contains 3
#guard t3.contains 4
#guard !t3.contains 7

def Tree.mirror {α} (tree : Tree α) : Tree α :=
  match tree with
  | .nil => .nil
  | .branch val left right => .branch val right.mirror left.mirror

#guard null.mirror matches .nil
#guard t1.mirror matches .branch 3 .nil .nil
#guard t2.mirror matches .branch 4 .nil (.branch 3 .nil .nil)
#guard t3.mirror matches .branch 5 (.branch 4 .nil (.branch 3 .nil .nil)) (.branch 3 .nil .nil)

def Tree.toList {α} (tree : Tree α) : List α :=
  match tree with
  | .nil => .nil
  | .branch val left right => left.toList ++ [val] ++ right.toList

#guard null.toList == []
#guard t1.toList == [3]
#guard t2.toList == [3, 4]
#guard t3.toList == [3, 5, 3, 4]

def Tree.sizeAndSum (tree : Tree Nat) : Nat × Nat :=
  match tree with
  | .nil => (0, 0)
  | .branch val left right =>
    let (lSize, lSum) := left.sizeAndSum
    let (rSize, rSum) := right.sizeAndSum
    (1 + lSize + rSize, val + lSum + rSum)

def Tree.fold {Val Acc} (tree : Tree Val) (accOfNil : Acc) (combine : Val → (ofLeft : Acc) → (ofRight : Acc) → Acc) : Acc :=
  match tree with
  | .nil => accOfNil
  | .branch val left right =>
    let l := left.fold accOfNil combine
    let r := right.fold accOfNil combine
    combine val (ofLeft := l) (ofRight := r)

#guard null.sizeAndSum == (0, 0)
#guard t1.sizeAndSum == (1, 3)
#guard t2.sizeAndSum == (2, 7)
#guard t3.sizeAndSum == (4, 15)

def Tree.sumAndList (tree : Tree Nat) : Nat × List Nat :=
  match tree with
  | .nil => (0, [])
  | .branch val left right =>
    let (sumL, listL) := left.sumAndList
    let (sumR, listR) := right.sumAndList
    (val + sumL + sumR, listL ++ [val] ++ listR)

structure WithLog (ω α : Type) where
  logs : List ω
  val : α

def WithLog.bind' {ω α β} (logged : WithLog ω α) (f : α → WithLog ω β) : WithLog ω β :=
  let nextLogged := f logged.val
  WithLog.mk (logged.logs ++ nextLogged.logs) nextLogged.val

def WithLog.save {ω} (item : ω) : WithLog ω Unit :=
  {logs := [item], val := ()}

def WithLog.ok {ω α} (val : α) : WithLog ω α :=
  {logs := [], val}

instance {ω} : Monad' (WithLog ω) where
  bind' := WithLog.bind'
  pure' := WithLog.ok

def Tree.sumAndList' (tree : Tree Nat) : WithLog Nat Nat :=
  match tree with
  | .nil => pure' 0
  | .branch val left right =>
    left.sumAndList'
      >>=' λ leftSum => WithLog.save val
      >>=' λ () => right.sumAndList'
      >>=' λ rightSum =>
        pure' (leftSum + val + rightSum)

#guard null.sumAndList' matches { logs := [], val := 0 }
#guard t1.sumAndList' matches { logs := [3], val := 3 }
#guard t2.sumAndList' matches { logs := [3, 4], val := 7 }
#guard t3.sumAndList' matches { logs := [3, 5, 3, 4], val := 15 }

def _root_.List.sumElemsAndLogEvens (xs : List Nat) : WithLog Nat Nat :=
  match xs with
  | [] => pure' 0
  | val :: rest =>
    (if val % 2 == 0 then WithLog.save val else pure' ())
      >>=' λ () => rest.sumElemsAndLogEvens
      >>=' λ sum => pure' (sum + val)

#guard List.sumElemsAndLogEvens [] matches { logs := [], val := 0 }
#guard List.sumElemsAndLogEvens [3] matches { logs := [], val := 3 }
#guard List.sumElemsAndLogEvens [4] matches { logs := [4], val := 4 }
#guard List.sumElemsAndLogEvens [0] matches { logs := [0], val := 0 }
#guard List.sumElemsAndLogEvens [1, 3, 5] matches { logs := [], val := 9 }
#guard List.sumElemsAndLogEvens [1, 2, 3, 4, 5, 6] matches { logs := [2, 4, 6], val := 21 }
#guard List.sumElemsAndLogEvens [6, 1, 2, 2, 4] matches { logs := [6, 2, 2, 4], val := 15 }

def collatzStep (n : Nat) : WithLog Nat Nat :=
  WithLog.save n >>=' λ () =>
    pure' (if n % 2 == 0 then n / 2 else 3 * n + 1)

#guard collatzStep 6 matches { logs := [6], val := 3 }
#guard collatzStep 3 matches { logs := [3], val := 10 }
#guard collatzStep 1 matches { logs := [1], val := 4 }
#guard collatzStep 0 matches { logs := [0], val := 0 }

def collatz (start nSteps : Nat) : WithLog Nat Nat :=
  match nSteps with
  | 0 => pure' start
  | n + 1 => collatzStep start >>=' λ next => collatz next n

#guard collatz 6 0 matches { logs := [], val := 6 }
#guard collatz 6 1 matches { logs := [6], val := 3 }
#guard collatz 6 3 matches { logs := [6, 3, 10], val := 5 }
#guard collatz 6 8 matches { logs := [6, 3, 10, 5, 16, 8, 4, 2], val := 1 }
#guard collatz 1 3 matches { logs := [1, 4, 2], val := 1 }

-- p4

def boringTicket : Nat → (Nat × Nat) := λ n => (n, n + 1)

def boringThreeTickets (n : Nat) : (Nat × Nat × Nat) × Nat :=
  let (n1, next) := boringTicket n
  let (n2, next) := boringTicket next
  let (n3, next) := boringTicket next
  ((n1, n2, n3), next)

def State (σ α : Type) : Type := σ → α × σ

def State.ok {α σ} (val : α) : State σ α :=
  λ state => (val, state)

def State.bind' {σ α β} (x : State σ α) (f : α → State σ β) : State σ β :=
  λ state =>
    let (a, next) := x state
    (f a) next

instance {σ} : Monad' (State σ) where
  bind' := State.bind'
  pure' := State.ok

def ticket : State Nat Nat := boringTicket

def ticketMul1 : State Nat Nat :=
  λ n =>
    let (drawn, next) := ticket n
    (drawn * 10, next)

#guard ticketMul1 5 == (50, 6)

def ticketMul2 : State Nat Nat :=
  λ n =>
    let (drawn, next) := ticket n
    State.ok (10 * drawn) <| next

#guard ticketMul2 5 == (50, 6)

def ticketMul3 : State Nat Nat :=
  λ n =>
    let (drawn, next) := ticket n
    let f drawn := State.ok (10 * drawn)
    (f drawn) next

#guard ticketMul3 5 == (50, 6)

def ticketMul : State Nat Nat :=
  ticket >>=' λ drawn => State.ok (10 * drawn)

#guard ticketMul 5 == (50, 6)

def ticketMul' : State Nat Nat :=
  ticket >>=' State.ok ∘ (· * 10)

#guard ticketMul' 5 == (50, 6)

-- p9

inductive Expression (BinaryOp : Type)
  | atom (n : Int)
  | binary (op : BinaryOp) (left right : Expression BinaryOp)

inductive BinOp
  | plus
  | minus
  | times
  | div

abbrev Expr := Expression BinOp

def anExpression : Expr :=
  .binary .div (.atom 14)
    (.binary .minus (.atom 45)
      (.binary .times (.atom 5) (.atom 9)))

-- weird but the only reasonable choice that conserves totality without adding
-- friction with Option
#guard 14 / 0 == 0
#guard 1 - 5 == 0

def BinOp.fn (op : BinOp) : Int → Int → Option Int :=
  match op with
  | .plus => λ a b => .some (a + b)
  | .minus => λ a b => .some (a - b)
  | .times => λ a b => .some (a * b)
  | .div => λ a b => if b = 0 then .none else .some (a / b)

def Expression.evaluateOpt (expr : Expr) : Option Int :=
  match expr with
  | .atom n => .some n
  | .binary op left right =>
    left.evaluateOpt >>= λ l =>
    right.evaluateOpt >>= λ r =>
    op.fn l r

@[inline]
public def _root_.Option.okOrElse (g : Thunk ε) (opt : Option α) : Except ε α :=
  match opt with
  | .some val => .ok val
  | .none => .error g.get

@[inline]
public def _root_.Option.okOr (e : ε) (opt : Option α) : Except ε α :=
  match opt with
  | .some val => .ok val
  | .none => .error e

structure DivisionByZeroErr where
  dividend : Int

instance : ToString DivisionByZeroErr where
  toString e := s!"Attempted division of {e.dividend} by 0"

def BinOp.fn' (op : BinOp) (l r : Int) : Except DivisionByZeroErr Int :=
  op.fn l r |>.okOr { dividend := l }

def Expression.evaluateRes (expr : Expr) : Except DivisionByZeroErr Int :=
  match expr with
  | .atom n => .ok n
  | .binary op left right =>
    left.evaluateRes >>= λ l =>
    right.evaluateRes >>= λ r =>
    op.fn' l r

def Expression.evaluateM {m : Type → Type} [Monad m] (expr : Expr)
  (apply : BinOp → Int → Int → m Int) : m Int :=
  match expr with
  | .atom n => pure n
  | .binary op left right =>
    left.evaluateM apply >>= λ l =>
    right.evaluateM apply >>= λ r =>
    apply op l r

-- p11

-- 1 + (2|5) = 3|6
-- 1 + 2/0 = ∅
-- 90 / ((-5|5) + 5) = 90 / (10|0) = 9

section p11

inductive Many (α : Type)
  | empty
  | val (a : α) (rest : Thunk (Many α))

def m0 : Many Nat := .empty
def m1 : Many Nat := .val 3 (.mk λ () => m0)
def m2 : Many Nat := .val 4 (.mk λ () => m1)

variable {α : Type}

def Many.one (x : α) : Many α := .val x (.mk λ () => .empty)

#guard Many.one 3 matches .val 3 _
#guard match Many.one 3 with
  | .val _ rest => (rest.get matches .empty)
  | .empty => false

def Many.union (left right : Many α) : Many α :=
  match left with
  | .empty => right
  | .val x rest => .val x (.mk λ () => rest.get.union right)

#guard m0.union m0 matches .empty
#guard m0.union m1 matches .val 3 _
#guard m1.union m0 matches .val 3 _
#guard m2.union m1 matches .val 4 _
#guard match m1.union m2 with
  | .val _ rest => (rest.get matches .val 4 _)
  | .empty => false
#guard match m1.union m0 with
  | .val _ rest => (rest.get matches .empty)
  | .empty => false

def Many.fromList (xs : List α) : Many α :=
  xs.reverse.foldl (λ acc x => .val x (.mk λ () => acc)) .empty

#guard Many.fromList ([] : List Nat) matches .empty
#guard Many.fromList [3] matches .val 3 _
#guard match Many.fromList [3] with
  | .val _ rest => (rest.get matches .empty)
  | .empty => false
#guard match Many.fromList [4, 3] with
  | .val _ rest => (rest.get matches .val 3 _)
  | .empty => false

def Many.take (xs : Many α) (n : Nat) : List α :=
  go xs n [] |> List.reverse
where go xs n acc :=
  if n = 0 then acc else
    match xs with
    | .empty => acc
    | .val x rest => go rest.get (n - 1) (x :: acc)

#guard m0.take 2 == []
#guard m2.take 0 == []
#guard m2.take 1 == [4]
#guard m2.take 2 == [4, 3]
#guard m2.take 7 == [4, 3]

def Many.takeAll (xs : Many α) : List α :=
  go xs [] |> List.reverse
where go xs acc :=
  match xs with
  | .empty => acc
  | .val x rest => go rest.get (x :: acc)

#guard m0.takeAll == []
#guard m1.takeAll == [3]
#guard m2.takeAll == [4, 3]

instance : Pure' Many where
  pure' := Many.one

def Many.bind' {α β} (xs : Many α) (f : α → Many β) : Many β :=
  match xs with
  | .empty => .empty
  | .val x rest => (f x).union (rest.get.bind' f)

instance : Bind' Many where
  bind' := Many.bind'

instance : Monad' Many where

end p11

end My
