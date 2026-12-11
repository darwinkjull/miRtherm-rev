#!/bin/sh
# Check that target sequences give the same site whether they are written with
# T, U, lowercase letters or a mix of T and U (read_fasta converts U to T).
# Each record in tests/data/alphabet.fa holds the same perfect miR-956-3p site,
# except negative_control, which has none.
# usage: make && tests/alphabet.sh
set -e
dir=$(dirname "$0")
out=$("$dir/../mirtherm" "$dir/data/mir-956-3p.fa" "$dir/data/alphabet.fa" -energy -20 -T 25)

# Site lines (miRNA, score, energy, start, end) under the UTR named $1.
sites() {
  printf '%s\n' "$out" | awk -F'\t' -v id="$1" '
    NF == 1 && $0 != "" && $0 !~ /^#/ { cur = $0; next }
    NF > 1 && cur == id { print $1 "\t" $2 "\t" $3 "\t" $4 "\t" $5 }'
}

expected=$(printf 'dme-miR-956-3p\t75\t-49.09\t21\t43')
fail=0
for id in dna_T rna_U rna_lowercase mixed_T_and_U; do
  got=$(sites "$id")
  if [ "$got" = "$expected" ]; then
    echo "ok    $id"
  else
    echo "FAIL  $id: expected [$expected], got [$got]"
    fail=1
  fi
done
got=$(sites negative_control)
if [ -z "$got" ]; then echo "ok    negative_control"; else echo "FAIL  negative_control: expected no sites, got [$got]"; fail=1; fi

[ "$fail" -eq 0 ] && echo "all alphabet checks passed"
exit "$fail"
