-- Written by Claude.

module

public import Tests.Infra.TestSuite
public import Tests.Roadmap
public import Tests.Runner

import Tests.Ansi

public inductive Input
  | line (text : String)
  | unterminated (text : String)
  | pause
  | signal (name : String)

public instance : Coe String Input where
  coe := .line

public structure Session where
  file : List String := ["one", "two", "three"]
  setup : String := ""
  options : List String := ["-s"]
  operands : List String := ["file"]
  onTerminal : Bool := false
  commands : List Input
  filter : String := "cat"
  prints : List String := []
  endsAtPrompt : Bool := false
  leaves : List String := file
  leavesIn : String := "file"
  leavesNothing : Bool := false
  diagnoses : Bool := false
  succeeds : Bool := true
  checksExit : Bool := true

namespace Session

inductive Stderr
  | nothing
  | anything
  | text (contents : String)

instance : BEq Stderr where
  beq stderr stderr' := (stderr matches .nothing) == (stderr' matches .nothing)

structure Observation where
  prints : String
  leaves : Option String
  stderr : Stderr
  succeeds : Bool
  finishes : Bool
  deriving BEq

def toText (lines : List String) : String :=
  String.join (lines.map (· ++ "\n"))

def expected (session : Session) : Observation where
  prints := if session.endsAtPrompt then "\n".intercalate session.prints else toText session.prints
  leaves := if session.leavesNothing then .none else .some (toText session.leaves)
  stderr := if session.diagnoses then .anything else .nothing
  succeeds := session.succeeds || !session.checksExit
  finishes := true

def pauseLength : UInt32 := 150

def secondsAllowed : Nat := 10

def feed (stdin : IO.FS.Handle) (pidFile : System.FilePath) (input : Input) : IO Unit := do
  match input with
  | .line text => stdin.putStr s!"{text}\n"
  | .unterminated text => stdin.putStr text
  | .pause => IO.sleep pauseLength
  | .signal name =>
    IO.sleep pauseLength
    let pid := (← IO.FS.readFile pidFile).trimAscii.toString
    discard <| IO.Process.output { cmd := "kill", args := #["-s", name, pid] }
    IO.sleep pauseLength

def feedAll (stdin : IO.FS.Handle) (pidFile : System.FilePath) (session : Session) : IO Unit := do
  try
    for input in session.commands do
      feed stdin pidFile input
      stdin.flush
      if session.onTerminal then IO.sleep pauseLength
  catch
    | .resourceVanished .. => pure ()
    | err => throw err

def launcher (session : Session) : String :=
  "\n".intercalate [
    "echo $$ > ../pid",
    "ulimit -t 5",
    if session.onTerminal then "stty -echo -onlcr" else "",
    session.setup,
    "exec \"$0\" \"$@\""]

def spawn (ed work home : System.FilePath) (session : Session) :
    IO (IO.Process.Child { stdin := .piped, stdout := .piped, stderr := .piped }) := do
  let shell := #["sh", "-c", session.launcher, ed.toString]
    ++ session.options.toArray ++ session.operands.toArray
  let argv := if session.onTerminal then #["script", "-q", "/dev/null"] ++ shell else shell
  IO.Process.spawn {
    cmd := argv[0]!
    args := argv.drop 1
    cwd := .some work
    env := #[("HOME", .some home.toString), ("LC_ALL", .some "C")]
    stdin := .piped
    stdout := .piped
    stderr := .piped
    setsid := true
  }

def waitOrKill {cfg : IO.Process.StdioConfig} (child : IO.Process.Child cfg) :
    IO (Option UInt32) := do
  for _ in [0:secondsAllowed * 100] do
    if let .some exitCode ← child.tryWait then return .some exitCode
    IO.sleep 10
  child.kill
  discard child.wait
  pure .none

def filtered (command : String) (output : ByteArray) : IO String := do
  let { stdout, .. } ←
    IO.Process.binOutput { cmd := "sh", args := #["-c", command] } (.some output)
  pure (String.fromUTF8Lossy stdout)

def observe (ed : System.FilePath) (session : Session) : IO Observation :=
  IO.FS.withTempDir λ root => do
    let work := root / "work"
    let home := root / "home"
    IO.FS.createDir work
    IO.FS.createDir home
    IO.FS.writeFile (work / "file") (toText session.file)
    let (stdin, child) ← (← session.spawn ed work home).takeStdin
    let stdout ← IO.asTask (prio := .dedicated) child.stdout.readBinToEnd
    let stderr ← IO.asTask (prio := .dedicated) child.stderr.readBinToEnd
    if session.onTerminal then IO.sleep (2 * pauseLength)
    feedAll stdin (root / "pid") session
    let exitCode ← waitOrKill child
    let left := work / session.leavesIn
    let diagnostic ← IO.ofExcept stderr.get
    pure {
      prints := ← filtered session.filter (← IO.ofExcept stdout.get)
      leaves := ← if ← left.pathExists then .some <$> IO.FS.readFile left else pure .none
      stderr := if diagnostic.isEmpty then .nothing else .text (String.fromUTF8Lossy diagnostic)
      succeeds := exitCode == .some 0 || !session.checksExit
      finishes := exitCode.isSome
    }

def describeText (text : String) : String :=
  match text.splitOn "\n" |>.reverse with
  | [""] => "nothing"
  | "" :: lines => quoted lines.reverse
  | lines => s!"{quoted lines.reverse}, without a final newline"
where quoted (lines : List String) : String :=
  ", ".intercalate (lines.map λ line => s!"`{line}`")

def describeFile (contents : Option String) : String :=
  contents.elim "no file" describeText

def describeInput (input : Input) : String :=
  match input with
  | .line text => s!"`{text}`"
  | .unterminated text => s!"`{text}` without a newline"
  | .pause => "pause"
  | .signal name => s!"SIG{name}"

def describeExit (succeeds : Bool) : String :=
  if succeeds then "success" else "failure"

def describeEnding (finishes : Bool) : String :=
  if finishes then "by itself" else s!"killed after {secondsAllowed} seconds"

def describeStderr (stderr : Stderr) : String :=
  match stderr with
  | .nothing => "nothing"
  | .anything => "a diagnostic"
  | .text contents => describeText contents

def difference (label expected actual : String) : List String :=
  if expected == actual then [] else [
    s!"    {Ansi.dim s!"{label}, expected"}  {Ansi.green expected}",
    s!"    {Ansi.dim s!"{label}, actual"}    {Ansi.red actual}"]

def report (name : String) (expected actual : Observation) : String :=
  "\n".intercalate <|
    s!"  {Ansi.bold name}"
      :: difference "output" (describeText expected.prints) (describeText actual.prints)
      ++ difference "file" (describeFile expected.leaves) (describeFile actual.leaves)
      ++ (if expected.stderr == actual.stderr then [] else
        difference "stderr" (describeStderr expected.stderr) (describeStderr actual.stderr))
      ++ difference "exit" (describeExit expected.succeeds) (describeExit actual.succeeds)
      ++ difference "ended" (describeEnding expected.finishes) (describeEnding actual.finishes)

def name (session : Session) : String :=
  let setup := if session.setup.isEmpty then "" else s!"{session.setup}; "
  let invocation := " ".intercalate ("ed" :: session.options ++ session.operands)
  let terminal := if session.onTerminal then " on a terminal" else ""
  let commands := ", ".intercalate (session.commands.map describeInput)
  s!"{setup}{invocation}{terminal}: {commands}".replace "\n" "\\n"

def runAll (ed : System.FilePath) (label : String) (sessions : List Session) : Run :=
  λ keep => do
    let cases := sessions.map λ session =>
      { name := session.name, input := session, expected := session.expected }
    let cases := select label keep cases
    let observations ← cases.mapM λ (_, case) => IO.asTask (case.input.observe ed)
    let observed ← (cases.zip observations).mapM λ ((key, case), observation) => do
      pure (key, { case with input := ← IO.ofExcept observation.get })
    return runCases label
      { run := id, report := λ case actual => report case.name case.expected actual }
      observed

public def runGroups (ed : System.FilePath) (label : String)
    (groups : List (Group (List Session))) :
    List (Group Run) :=
  groups.map λ group => runAll ed s!"{label} {Ansi.dim s!"({group.describe})"}" <$> group

end Session
