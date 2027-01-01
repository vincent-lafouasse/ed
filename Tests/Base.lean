-- Written by Claude.

module

import Base.Extension.Bool
import Base.Combinator
import Base.Extension.Option
import Base.Extension.String
import Tests.Infra.Instances
import Tests.Parser

namespace Tests

def withoutFirstCharacter := parserSuite (λ (s : String) => s.popFront.toString) [
  ("abc", "bc"),
  ("a", ""),
  ("", ""),
  ("éa", "a")]

def withoutLastCharacter := parserSuite (λ (s : String) => s.pop.toString) [
  ("abc", "ab"),
  ("a", ""),
  ("", ""),
  ("aé", "a")]

def sliceWithoutFirstCharacter := parserSuite (λ (s : String) => s.toSlice.popFront.toString) [
  ("abc", "bc"),
  ("", ""),
  ("éa", "a")]

def sliceWithoutLastCharacter := parserSuite (λ (s : String) => s.toSlice.pop.toString) [
  ("abc", "ab"),
  ("", ""),
  ("aé", "a")]

def eitherPredicate :=
  parserSuite (λ (a, b) => Combinator.either (λ () => a) (λ () => b) ()) [
    ((true, true), true),
    ((true, false), true),
    ((false, true), true),
    ((false, false), false)]

def bothPredicates :=
  parserSuite (λ (a, b) => Combinator.both (λ () => a) (λ () => b) ()) [
    ((true, true), true),
    ((true, false), false),
    ((false, true), false),
    ((false, false), false)]

def negatedPredicate := parserSuite (Combinator.not id) [
  (true, false),
  (false, true)]

def someWhenTrue := parserSuite (Bool.thenSome 1) [
  (true, .some 1),
  (false, .none)]

def lazilySomeWhenTrue := parserSuite (Bool.then (Thunk.mk λ () => 1)) [
  (true, .some 1),
  (false, .none)]

def errorWhenFalse := parserSuite (Bool.okOr "wrong") [
  (true, .ok ()),
  (false, .error "wrong")]

def lazyErrorWhenFalse := parserSuite (Bool.okOrElse (Thunk.mk λ () => "wrong")) [
  (true, .ok ()),
  (false, .error "wrong")]

def errorWhenNone := parserSuite (Option.okOr "missing") [
  (.some 1, .ok 1),
  (.none, .error "missing")]

def lazyErrorWhenNone := parserSuite (Option.okOrElse (Thunk.mk λ () => "missing")) [
  (.some 1, .ok 1),
  (.none, .error "missing")]

end Tests
