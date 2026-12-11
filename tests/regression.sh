#!/bin/sh
# Regression test: rerun miR-956-3p on the 400 example UTRs at three
# temperatures and compare byte for byte with the reference outputs in
# tests/data/ref. Any change in results, intended or not, makes this fail.
#
# usage: make && tests/regression.sh
#        tests/regression.sh --update   # rewrite the references after an
#                                        # intended change; review the git diff
dir=$(dirname "$0")
utrs="$dir/../docs/example_utrs.fasta"
mir="$dir/data/mir-956-3p.fa"
fail=0
for T in 15 25 37; do
  ref="$dir/data/ref/mir-956-3p-${T}C.txt"
  if [ "$1" = "--update" ]; then
    "$dir/../mirtherm" "$mir" "$utrs" -energy -20 -T "$T" > "$ref" && echo "wrote $ref"
  else
    printf '%s C: ' "$T"
    sh "$dir/compare.sh" "$mir" "$utrs" "$ref" -energy -20 -T "$T" || fail=1
  fi
done
[ "$1" = "--update" ] || { [ "$fail" -eq 0 ] && echo "all regression checks passed"; }
exit "$fail"
