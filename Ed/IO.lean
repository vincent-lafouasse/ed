module

public import Base.Collections.ByteSlice

public inductive BytesOrEof
  | bytes (bytes : My.ByteSlice)
  | eof

public def BytesOrEof.get? (self : BytesOrEof) : Option My.ByteSlice :=
  match self with
  | .bytes bs => .some bs
  | .eof => .none

public def BytesOrEof.map (self : BytesOrEof) (f : My.ByteSlice → My.ByteSlice) : BytesOrEof  :=
  match self with
  | .bytes bs => .bytes (f bs)
  | .eof => .eof

public partial def Input.readlineBytes (stream : IO.FS.Stream) : IO BytesOrEof :=
  go ∅ stream
where go (acc : ByteArray) (stream : IO.FS.Stream) : IO BytesOrEof := do
  let byteSingleton ← stream.read 1
  let acc := acc.append byteSingleton
  match byteSingleton[0]?.map Char.ofUInt8 with
  | .some '\n' => return .bytes acc
  | .none => return if acc.isEmpty then .eof else .bytes acc
  | .some _ => go acc stream
