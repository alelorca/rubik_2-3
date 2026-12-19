#!/bin/sh
# Regression tests for rubik_2^3. Usage: tests/check.sh [full]
# "full" also runs -q, -f and -e -q through every level, in parallel.
cd "$(dirname "$0")/.." || exit 1
BIN="./rubik_2^3"
TMP=$(mktemp -d) || exit 1
trap 'rm -rf "$TMP"' EXIT

# levels NAME STYLE BASE MAXLEVEL "COUNTS": checks the turns found per level,
# the number of rows printed, and every operation id against its sequence.
# STYLE may hold several options, such as "-e -q".
levels(){
  { "$BIN" $2 "$4" || echo "FAILED RUN"; } | awk -v n="$3" -v want="$5" '
    BEGIN { split("+X +Y +Z -X -Y -Z :X :Y :Z", t, " "); for (i in t) val[t[i]] = i }
    /^FAILED RUN/ { bad = 1; print "  program exited with an error" }
    /^Level/ { for (i = 1; i <= NF; i++) if ($i == "finished.") got = got (got == "" ? "" : " ") $(i+1); next }
    $1 ~ /^-?[0-9]+$/ && $2 ~ /^(E|([-+:][XYZ])+)$/ {
      rows++; id = 0
      if ($2 != "E") for (i = 1; i < length($2); i += 2) id = id*n + val[substr($2, i, 2)]
      if (id != $1 + 0 && !bad++) print "  wrong id: " $0
    }
    END {
      m = split(want, w, " "); for (i = 1; i <= m; i++) total += w[i]
      if (got != want) { bad = 1; print "  levels: got " got ", want " want }
      if (rows != total) { bad = 1; print "  rows: got " rows+0 ", want " total }
      exit bad ? 1 : 0
    }' > "$TMP/$1.log"
  if [ $? -eq 0 ]; then echo "ok   $1"; else echo "FAIL $1"; cat "$TMP/$1.log"; : > "$TMP/failed"; fi
}

# rejects NAME ARGS...: the program must exit with status 1 and an error
rejects(){
  name=$1; shift
  "$BIN" "$@" > /dev/null 2> "$TMP/err"; rc=$?
  if [ $rc -eq 1 ] && grep -q Error "$TMP/err"; then echo "ok   $name"
  else echo "FAIL $name (exit $rc)"; : > "$TMP/failed"; fi
}

rejects "missing number" -c -s
rejects "not a number" -c -q abc
rejects "trailing garbage" -c -q 3x
rejects "unwritable output file" -q 1 -o "$TMP/missing/out"

rejects "solve: no position" --solve
rejects "solve: not a sticker" --solve "(az)"
rejects "solve: reference corner" --solve "(emu)"
rejects "solve: broken corner" --solve "(ab)"
rejects "solve: wrong order" --solve "(aq)"
rejects "solve: twisted corner" --solve "(aiq)"

# solves NAME STYLE MOVES POSITION: the solution must have MOVES moves, use
# only the turns of STYLE and bring every sticker of POSITION home
solves(){
  "$BIN" --solve "$4" "$2" | awk -v style="$2" -v want="$3" -v pos="$4" '
    BEGIN {
      turn["X"] = "(abcd)(itnw)(jqox)"; turn["Y"] = "(awhr)(dvgq)(ijkl)"; turn["Z"] = "(alfo)(bigp)(qrst)"
      for (f in turn) cycles(turn[f], f)
      times["+"] = 1; times[":"] = 2; times["-"] = 3
      cycles(pos, "P"); split("a b c d e f g h i j k l m n o p q r s t u v w x", s, " ")
      for (i in s) at[s[i]] = go("P", s[i])
    }
    function cycles(text, f,   c, n, i, j, l) {
      n = split(text, c, /[()]+/)
      for (i = 1; i <= n; i++) { l = length(c[i]); for (j = 1; j <= l; j++) to[f, substr(c[i], j, 1)] = substr(c[i], j % l + 1, 1) }
    }
    function go(f, x) { return ((f, x) in to) ? to[f, x] : x }
    $1 ~ /^[0-9]+\.$/ {
      moves++; d = substr($2, 1, 1); f = substr($2, 2, 1)
      if ((style == "-s" && d != "+") || (style == "-q" && d == ":")) bad = 1
      for (i in s) for (k = 0; k < times[d]; k++) at[s[i]] = go(f, at[s[i]])
    }
    END { for (i in s) if (at[s[i]] != s[i]) bad = 1; exit (bad || moves + 0 != want) ? 1 : 0 }'
  if [ $? -eq 0 ]; then echo "ok   $1"; else echo "FAIL $1"; : > "$TMP/failed"; fi
}
solves "solve: solved cube" -q 0 "E"
solves "solve: example" -q 3 "(aiq)(bcrhwfoxgvdstnlkjp)"
solves "solve: hardest -s" -s 19 "(akjivdqhw)(bp)(fo)(glr)(st)"
solves "solve: hardest -q" -q 14 "(alvwighjqrkd)(bto)(cpnsxf)"
solves "solve: hardest -f" -f 11 "(abfcgdh)(itpnrwk)(jvqosxl)"

levels s-10 -s 3 10 "1 3 9 27 78 216 583 1546 4035 10320 25824"
levels q-7 -q 6 7 "1 6 27 120 534 2256 8969 33058"
levels f-6 -f 9 6 "1 9 54 321 1847 9992 50136"
levels e-s-10 "-e -s" 3 10 "1 1 3 9 26 72 195 516 1347 3440 8608"
levels e-q-7 "-e -q" 6 7 "1 2 9 40 178 752 2991 11020"
levels e-f-6 "-e -f" 9 6 "1 3 18 107 617 3332 16712"

if [ "$1" = full ]; then
  levels q-full -q 6 14 "1 6 27 120 534 2256 8969 33058 114149 360508 930588 1350852 782536 90280 276" &
  levels f-full -f 9 11 "1 9 54 321 1847 9992 50136 227536 870072 1887748 623800 2644" &
  levels e-q-full "-e -q" 6 14 "1 2 9 40 178 752 2991 11020 38051 120172 310200 450312 260888 30116 96" &
  wait
fi

[ ! -e "$TMP/failed" ]
