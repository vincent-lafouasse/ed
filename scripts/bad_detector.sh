# -k prints the key of each line, to paste into bad_ignore
keys=0
if [ "${1:-}" = -k ]; then keys=1; shift; fi

if [ $# -gt 0 ]; then paths=("$@"); else paths=(Ed Base); fi

if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  red=$'\033[1;31m' yellow=$'\033[1;33m' blue=$'\033[1;34m' reset=$'\033[0m'
  grep_color=always
else
  red='' yellow='' blue='' reset=''
  grep_color=never
fi

status=0
ignore_file=$(dirname "$0")/bad_ignore

# prints `file:line:<TAB>file declaration: text` for every line
# unindented lines that are not declarations belong to the next one
index_lines() {
  find "${paths[@]}" -name '*.lean' -exec awk '
    function put(where, name, text) { print where "\t" file " " name ": " text }
    function flush(name) { for (i = 1; i <= n; i++) put(wheres[i], name, texts[i]); n = 0 }
    function declared(line) {
      gsub(/@\[[^]]*\] */, "", line)
      while (sub(/^(public|private|protected|noncomputable|partial|unsafe|scoped|local) +/, "", line)) {}
      if (line !~ /^(def|theorem|abbrev|instance|structure|inductive|class|example|opaque|axiom)( |$)/) return ""
      split(line, words, /[ :({]+/)
      return words[2] == "" ? words[1] : words[2]
    }
    FNR == 1 { flush("-"); file = FILENAME; decl = "-" }
    !NF { next }
    {
      where = FILENAME ":" FNR ":"
      text = $0
      gsub(/^ +| +$/, "", text)
      name = declared($0)
      if (name != "") { decl = name; flush(decl) }
      else if (/^[^ ]/ && !/^(where|termination_by|decreasing_by|[|)])/ || n) {
        n++; wheres[n] = where; texts[n] = text; next
      }
      put(where, decl, text)
    }
    END { flush("-") }' {} +
}

index=$(index_lines)
ignored=$(grep -v -e '^#' -e '^$' "$ignore_file" 2> /dev/null)

# every alarm raised, ignored or not, as `[pattern] file declaration: text`
raised=$(mktemp)
trap 'rm -f "$raised"' EXIT

# drops the lines ignored for this pattern, or prints their keys with -k
filter_ignored() {
  pattern=$1 raised=$raised awk -F '\t' -v keys="$keys" '
    FNR == 1 { part++ }
    part == 1 { ignored[$0]; next }
    part == 2 { key[$1] = $2; next }
    {
      plain = $0
      gsub(/\033\[[0-9;]*[mK]/, "", plain)
      where = match(plain, /^[^:]+:[0-9]+:/) ? substr(plain, 1, RLENGTH) : ""
      if (!(where in key)) { print; next }
      alarm = "[" ENVIRON["pattern"] "] " key[where]
      print alarm >> ENVIRON["raised"]
      if (alarm in ignored) next
      print keys ? alarm : $0
    }' <(printf '%s\n' "$ignored") <(printf '%s\n' "$index") -
}

# prints the ignored keys that were raised more times than they are in bad_ignore
ambiguous() {
  awk '
    FNR == 1 { part++ }
    part == 1 { if ($0 != "") listed[$0]++; next }
    $0 in listed { found[$0]++ }
    END {
      for (key in found) if (found[key] > listed[key])
        print found[key] " raised, " listed[key] " ignored: " key
    }' <(printf '%s\n' "$ignored") "$raised"
}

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
  report "$severity" "$pattern" "$message" "$(except "$@" <<< "$res")"
}

report() {
  local severity=$1 pattern=$2 message=$3 res color

  res=$(filter_ignored "$pattern" <<< "$4")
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
check info  'COWARD'    '-- prove this you coward' 'Base/Collections/'
check info  'FIXME'     '-- not implemented'
check info  '.error _'  '-- error thrown away'
check_regex info ' [=!]= \.' '-- comparing with a constructor'
check_regex info '\.drop [2-9]' '-- magic number'
report info '' '-- write this you coward' 'binary search
splitting into lines'

if [ $# -eq 0 ]; then
  report warn '' '-- in bad_ignore but never raised' \
    "$(grep -vxF -f "$raised" <<< "$ignored")"
  report warn '' '-- ambiguous in bad_ignore. list it once per copy if they are all fine' "$(ambiguous)"
fi

exit "$status"
