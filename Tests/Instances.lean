module

import all Ed.Entry

deriving instance Repr for Except

deriving instance Repr for Address

deriving instance BEq, Repr for Address.ParseError

deriving instance Repr for Address.Separator

deriving instance Repr for Address.Chain

deriving instance BEq, Repr for Command.Kind

deriving instance BEq, Repr for Command.Raw

deriving instance BEq, Repr for Command

deriving instance BEq, Repr for Command.Error
