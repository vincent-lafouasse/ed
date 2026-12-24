if [ $# -gt 0 ]; then paths=("$@"); else paths=(Ed Base); fi

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  red=$'\033[1;31m' yellow=$'\033[1;33m' blue=$'\033[1;34m' reset=$'\033[0m'
  grep_color=always
else
  red='' yellow='' blue='' reset=''
  grep_color=never
fi

status=0

check() {
  local severity=$1 pattern=$2 message=$3 except=${4:-} color res rc

  res=$(grep -rnF --include='*.lean' --color="$grep_color" -e "$pattern" -- "${paths[@]}")
  rc=$?

  if [ "$rc" -gt 1 ]; then status=2; fi
  if [ -n "$except" ]; then res=$(grep -vF -e "$except" <<< "$res"); fi
  if [ -z "$res" ]; then return; fi

  case $severity in
    error) color=$red; if [ "$status" -eq 0 ]; then status=1; fi ;;
    warn)  color=$yellow ;;
    *)     color=$blue ;;
  esac

  printf '%s%s%s\n%s\n\n' "$color" "$message" "$reset" "$res"
}

check warn  'ofUInt8'   '-- careful with non ascii bytes'
check warn  'toUInt8'   '-- non injective; keeps the low byte of the number. fine on ascii literals'
check error 'ofNat'     '-- fallible but doesnt feel like telling you. Char gives 0, UInt8 wraps'
check warn  'getLine'   '-- might replace invalid characters to try and save you'
check error 'fromUTF8!' '-- prefer the version that returns Option'
check info  'toString'  '-- does non trivial things. beware'
check info  'toByteSlice'  '-- just use the coercion' 'coe := '
check warn  'fromUTF8Lossy' '-- for messages only, replaces invalid bytes'
check warn  'readFile'  '-- throws on invalid utf8. readBinFile takes anything'
check warn  'readToEnd' '-- throws on invalid utf8. readBinToEnd takes anything'
check error 'FS.lines'  '-- might replace invalid characters, like getLine'
check warn  'Handle.mk' '-- .write mode empties the file as soon as it is opened'
check warn  'withFile'  '-- .write mode empties the file as soon as it is opened'
check error ']!'        '-- panicking doesnt stop the program, it carries on with a default value'
check error 'get!'      '-- panicking doesnt stop the program, it carries on with a default value'
check error 'head!'        '-- panicking doesnt stop the program, it carries on with a default value'
check error 'back!'        '-- panicking doesnt stop the program, it carries on with a default value'
check error 'toNat!'       '-- panicking doesnt stop the program, it carries on with a default value'
check error 'toInt!'       '-- panicking doesnt stop the program, it carries on with a default value'
check error 'panic!'       '-- panicking doesnt stop the program, it carries on with a default value'
check error 'unreachable!' '-- panicking doesnt stop the program, it carries on with a default value'
check error 'assert!'      '-- panicking doesnt stop the program, it carries on with a default value'
check warn  '.read 1'   '-- eof is not an error, it is an empty array'
check warn  'setIfInBounds' '-- does nothing when out of bounds, without telling you'
check warn  'writeFile' '-- empties the file first, a failed write loses the old contents'
check warn  'writeBinFile' '-- empties the file first, a failed write loses the old contents'
check info  '.stop'     '-- index into the underlying array, not into the slice'
check info  '.start'    '-- index into the underlying array, not into the slice'
check info  ' - '       '-- Nat stops at 0, UInt8 wraps'
check info  'partial'   '-- nobody checked that this terminates'
check info  'XXX'       '-- marked for rewrite'
check info  'COWARD'    '-- prove this you coward'

exit "$status"
