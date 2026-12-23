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
  local severity=$1 pattern=$2 message=$3 color res rc

  res=$(grep -rnF --include='*.lean' --color="$grep_color" -e "$pattern" -- "${paths[@]}")
  rc=$?

  if [ "$rc" -gt 1 ]; then status=2; fi
  if [ -z "$res" ]; then return; fi

  case $severity in
    error) color=$red; if [ "$status" -eq 0 ]; then status=1; fi ;;
    warn)  color=$yellow ;;
    *)     color=$blue ;;
  esac

  printf '%s%s%s\n%s\n\n' "$color" "$message" "$reset" "$res"
}

check warn  'ofUInt8'   '-- careful with non ascii bytes'
check error 'toUInt8'   '-- non injective; slices first byte of a potentially multi byte pattern'
check error 'ofNat'     '-- fallible but doesnt feel like telling you'
check warn  'getLine'   '-- might replace invalid characters to try and save you'
check error 'fromUTF8!' '-- prefer the version that returns Option'
check info  'toString'  '-- does non trivial things. beware'
check info  'toByteSlice'  '-- just use the coercion'

exit "$status"
