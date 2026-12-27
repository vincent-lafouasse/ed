module

@[expose] public section

namespace My

-- COWARD ByteSlice
structure ByteSlice where

namespace ByteSlice

-- COWARD ofByteArray
def ofByteArray (bytes : ByteArray) : ByteSlice :=
  sorry

instance : Coe ByteArray ByteSlice where
  coe := ofByteArray

-- COWARD toByteArray
def toByteArray (s : ByteSlice) : ByteArray :=
  sorry

-- COWARD drop
def drop (n : Nat) (s : ByteSlice) : ByteSlice :=
  sorry

-- COWARD popFront
def popFront (s : ByteSlice) : ByteSlice :=
  sorry

-- COWARD front?
def front? (s : ByteSlice) : Option UInt8 :=
  sorry

end ByteSlice

end My
