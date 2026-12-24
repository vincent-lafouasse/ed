if [ $# -gt 0 ]; then paths=("$@"); else paths=(Ed Base); fi

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  red=$'\033[1;31m' yellow=$'\033[1;33m' blue=$'\033[1;34m' reset=$'\033[0m'
  grep_color=always
else
  red='' yellow='' blue='' reset=''
  grep_color=never
fi

status=0

# drops the lines containing any of the arguments, ignoring colors
except() {
  awk '
    BEGIN { n = ARGC; for (i = 1; i < n; i++) except[i] = ARGV[i]; ARGC = 1 }
    {
      plain = $0
      gsub(/\033\[[0-9;]*[mK]/, "", plain)
      for (i = 1; i < n; i++) if (index(plain, except[i])) next
      print
    }' "$@"
}

# check severity pattern message [exception...]
check() { search -F "$@"; }
check_regex() { search -E "$@"; }

search() {
  local mode=$1 severity=$2 pattern=$3 message=$4 res rc
  shift 4

  res=$(grep -rn "$mode" --include='*.lean' --color="$grep_color" -e "$pattern" -- "${paths[@]}")
  rc=$?

  if [ "$rc" -gt 1 ]; then status=2; fi
  report "$severity" "$message" "$(except "$@" <<< "$res")"
}

check_long_defs() {
  local max=$1 message=$2 res

  res=$(find "${paths[@]}" -name '*.lean' -exec awk -v max="$max" '
    function flush() { if (lines > max) print file ":" start ": " lines " lines: " name; lines = 0 }
    FNR == 1 { flush(); inside = 0 }
    /^[^ ]/ {
      if ($0 !~ /^where/) { flush(); inside = /^(@\[.*\] *)?([a-z]+ )*def / }
      if (inside && !lines) { file = FILENAME; start = FNR; name = $0 }
    }
    inside && NF { lines++ }
    END { flush() }' {} +)
  report info "$message" "$res"
}

report() {
  local severity=$1 message=$2 res=$3 color

  if [ -z "$res" ]; then return; fi

  case $severity in
    error) color=$red; if [ "$status" -eq 0 ]; then status=1; fi ;;
    warn)  color=$yellow ;;
    *)     color=$blue ;;
  esac

  printf '%s%s%s\n%s\n\n' "$color" "$message" "$reset" "$res"
}

check warn  'ofUInt8'   '-- careful with non ascii bytes' 'Base/Ascii.lean' 'match '
check warn  'toUInt8'   '-- non injective; keeps the low byte of the number. fine on ascii literals' "'.toUInt8"
check error 'ofNat'     '-- fallible but doesnt feel like telling you. Char gives 0, UInt8 wraps'
check warn  'getLine'   '-- might replace invalid characters to try and save you'
check error 'fromUTF8!' '-- prefer the version that returns Option'
check info  'toString'  '-- does non trivial things. beware' 'toString e :='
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
check info  '.stop'     '-- index into the underlying array, not into the slice' '.start == s.stop'
check info  '.start'    '-- index into the underlying array, not into the slice' '.start == s.stop'
check info  ' - '       '-- Nat stops at 0, UInt8 wraps' 'Base/Nat.lean' 'theorem '
check info  'partial def'  '-- nobody checked that this terminates'
check info  'XXX'       '-- marked for rewrite'
check info  'COWARD'    '-- prove this you coward'
check info  'FIXME'     '-- not implemented'
check info  '.error _'  '-- error thrown away'
check_regex info ' [=!]= \.' '-- comparing with a constructor. pattern match'
check_regex info '\.drop [2-9]' '-- magic number, has to agree with what was just parsed'
check_long_defs 20 '-- long. split it or find the repetition'

exit "$status"
