-- Written by Claude.

module

public import Ed.Config
import Tests.Parser

namespace Tests

deriving instance BEq for Config
deriving instance BEq for Config.ParseError

instance : ToString Config where
  toString cfg := s!"file: {cfg.file}, prompt: {cfg.prompt}, silent: {cfg.silent}"

def options := parserGroups Config.parse [
  .basic [.look] [
    ([], .ok {}),
    (["-s"], .ok { silent := true }),
    (["-s", "-s"], .ok { silent := true }),
    (["-p", "> "], .ok { prompt := .some "> " }),
    (["-p", ""], .ok { prompt := .some "" }),
    (["-p", "-s"], .ok { prompt := .some "-s" }),
    (["-p", "--"], .ok { prompt := .some "--" }),
    (["-s", "-p", "> "], .ok { silent := true, prompt := .some "> " }),
    (["-p", "> ", "-s"], .ok { silent := true, prompt := .some "> " }),
    (["-p"], .error .expectedPrompt),
    (["-s", "-p"], .error .expectedPrompt),
    (["-x"], .error (.unrecognisedOption "-x")),
    (["-s", "-x"], .error (.unrecognisedOption "-x")),
    (["--silent"], .error (.unrecognisedOption "--silent"))]]

def files := parserGroups Config.parse [
  .basic [.look] [
    (["a"], .ok { file := .some "a" }),
    (["-s", "a"], .ok { file := .some "a", silent := true }),
    (["a", "-s"], .ok { file := .some "a", silent := true }),
    (["-p", "> ", "a"], .ok { file := .some "a", prompt := .some "> " }),
    (["a", "-x"], .error (.unrecognisedOption "-x")),
    (["--"], .ok {}),
    (["--", "a"], .ok { file := .some "a" }),
    (["--", "-s"], .ok { file := .some "-s" }),
    (["--", "-x"], .ok { file := .some "-x" }),
    (["--", "--"], .ok { file := .some "--" }),
    (["-s", "--", "-p"], .ok { file := .some "-p", silent := true })]]

def groupedOptions := parserGroups Config.parse [
  .basic [.robustness] [
    (["-ss"], .ok { silent := true }),
    (["-p> "], .ok { prompt := .some "> " }),
    (["-ps"], .ok { prompt := .some "s" }),
    (["-sp", "> "], .ok { silent := true, prompt := .some "> " }),
    (["-sp> "], .ok { silent := true, prompt := .some "> " }),
    (["-sp"], .error .expectedPrompt)]]

end Tests
