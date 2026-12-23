-- Written by Claude.

module

namespace Ansi

def styled (code : Nat) (text : String) : String := s!"\x1b[{code}m{text}\x1b[0m"

public def bold := styled 1

public def dim := styled 2

public def red := styled 31

public def green := styled 32

end Ansi
