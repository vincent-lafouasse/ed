module

public import Ed.Config
import Tests.Parser

deriving instance BEq for Config

deriving instance BEq for Config.ParseError

instance : ToString Config where
  toString cfg := s!"file: {cfg.file}, prompt: {cfg.prompt}, silent: {cfg.silent}"

namespace Tests

def options :=
  parserSuite Config.parse
    [([], .ok {}),
      (["-s"], .ok { silent := true }),
      (["-s", "-s"], .ok { silent := true }),
      (["-p", "> "], .ok { prompt := some "> " }),
      (["-p", ""], .ok { prompt := some "" }),
      (["-p", "-s"], .ok { prompt := some "-s" }),
      (["-p", "--"], .ok { prompt := some "--" }),
      (["-s", "-p", "> "], .ok { silent := true, prompt := some "> " }),
      (["-p", "> ", "-s"], .ok { silent := true, prompt := some "> " }),
      (["-p"], .error .expectedPrompt),
      (["-s", "-p"], .error .expectedPrompt),
      (["-x"], .error (.unrecognisedOption "-x")),
      (["-s", "-x"], .error (.unrecognisedOption "-x")),
      (["--silent"], .error (.unrecognisedOption "--silent"))]

def files :=
  parserSuite Config.parse
    [(["a"], .ok { file := some "a" }),
      (["-s", "a"], .ok { file := some "a", silent := true }),
      (["a", "-s"], .ok { file := some "a", silent := true }),
      (["-p", "> ", "a"], .ok { file := some "a", prompt := some "> " }),
      (["a", "-x"], .error (.unrecognisedOption "-x")),
      (["--"], .ok {}),
      (["--", "a"], .ok { file := some "a" }),
      (["--", "-s"], .ok { file := some "-s" }),
      (["--", "-x"], .ok { file := some "-x" }),
      (["--", "--"], .ok { file := some "--" }),
      (["-s", "--", "-p"], .ok { file := some "-p", silent := true })]

end Tests
