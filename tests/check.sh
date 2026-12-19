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
