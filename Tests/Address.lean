module

import all Ed.Entry
import all Tests.Instances
import Tests.Parser

namespace Tests

def addressParse := parserSuite (withRest Address.parse) [
  ("", .ok (.implied, "")),
  ("p", .ok (.implied, "p")),
  (",", .ok (.implied, ",")),
  (".", .ok (.current, "")),
  (" .", .ok (.current, "")),
  (".p", .ok (.current, "p")),
  ("$", .ok (.last, "")),
  ("$,.", .ok (.last, ",.")),
  ("'a", .ok (.marked 'a', "")),
  ("  'a", .ok (.marked 'a', "")),
  ("'zp", .ok (.marked 'z', "p")),
  ("'", .error .absentMark),
  ("'A", .error (.invalidMark 'A')),
  ("'1", .error (.invalidMark '1')),
  ("'é", .error (.invalidMark 'é'))]

def chainParse := parserSuite (withRest Address.Chain.parse) [
  ("", .ok (.address .implied, "")),
  ("p", .ok (.address .implied, "p")),
  (".p", .ok (.address .current, "p")),
  (",", .ok (.chained .implied .comma (.address .implied), "")),
  (";p", .ok (.chained .implied .semicolon (.address .implied), "p")),
  (". , $", .ok (.chained .current .comma (.address .last), "")),
  (" , 'a", .ok (.chained .implied .comma (.address (.marked 'a')), "")),
  (".,$p", .ok (.chained .current .comma (.address .last), "p")),
  (".;", .ok (.chained .current .semicolon (.address .implied), "")),
  (",'a", .ok (.chained .implied .comma (.address (.marked 'a')), "")),
  (".;$,'b", .ok (.chained .current .semicolon (.chained .last .comma (.address (.marked 'b'))), "")),
  ("',$", .error (.invalidMark ',')),
  (".,'", .error .absentMark),
  (".,'A", .error (.invalidMark 'A'))]

end Tests
