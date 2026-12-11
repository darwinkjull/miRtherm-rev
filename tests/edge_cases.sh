#!/bin/sh
# Command line edge cases found in the December 2026 review:
#   - a site ending on the last nucleotide of a UTR is reported
#   - a UTR with an invalid character is skipped with a warning, the run
#     carries on, and the output keeps every id and blank line
#   - whitespace inside a sequence is ignored
#   - bad miRNAs, bad option values, -se below 8 and a wrong number of files
#     stop with exit code 1 and a message; -h and --version exit with 0
# usage: make && tests/edge_cases.sh
dir=$(dirname "$0")
bin="$dir/../mirtherm"
mir="$dir/data/mir-956-3p.fa"
edge="$dir/data/edge.fa"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0
ok()  { echo "ok    $1"; }
bad() { echo "FAIL  $1"; fail=1; }

# Site lines (miRNA, score, start, end) under the UTR named $2 in file $1.
sites() {
  awk -F'\t' -v id="$2" '
    NF == 1 && $0 != "" && $0 !~ /^#/ { cur = $0; next }
    NF > 1 && cur == id { print $1 "\t" $2 "\t" $4 "\t" $5 }' "$1"
}

"$bin" "$mir" "$edge" -energy -20 -T 25 > "$tmp/out" 2> "$tmp/err"
code=$?
site=$(printf 'dme-miR-956-3p\t75\t21\t43')

[ "$code" -eq 0 ] && ok "run with a bad UTR finishes (exit 0)" || bad "run with a bad UTR exited with $code"
[ "$(sites "$tmp/out" ends_at_last)" = "$site" ] && ok "site ending on the last nucleotide is found" \
  || bad "site ending on the last nucleotide: got [$(sites "$tmp/out" ends_at_last)]"
grep -q 'has_N' "$tmp/err" && ok "bad UTR is named in a warning" || bad "no warning naming has_N"
[ -z "$(sites "$tmp/out" has_N)" ] && grep -qx 'has_N' "$tmp/out" && ok "bad UTR is listed with no sites" \
  || bad "bad UTR should be listed with no sites"
[ "$(sites "$tmp/out" after_skipped)" = "$site" ] && ok "UTR after the skipped one (with spaces) is scanned" \
  || bad "UTR after the skipped one: got [$(sites "$tmp/out" after_skipped)]"
[ "$(grep -c '^$' "$tmp/out")" -eq 2 ] && ok "one blank line between each of the 3 UTRs" \
  || bad "expected 2 blank lines, got $(grep -c '^$' "$tmp/out")"

# expect_error NAME MESSAGE-PART ARGS... : must exit 1 and print MESSAGE-PART on stderr
expect_error() {
  name=$1; msg=$2; shift 2
  "$bin" "$@" > /dev/null 2> "$tmp/err"; code=$?
  if [ "$code" -eq 1 ] && grep -qi -- "$msg" "$tmp/err"; then ok "$name"
  else bad "$name: exit $code, stderr: $(head -1 "$tmp/err")"; fi
}
printf '>too_long\n%s\n' "TTTCGAGACCACTCTAATCCATTTTTCGAGACCACTCTAATCCATTTTTCGAGACCAC" > "$tmp/long.fa"
printf '>too_short\nTTTCGAGA\n' > "$tmp/short.fa"
printf '>bad_letter\nTTTCGAGACCANTCTAATCCATT\n' > "$tmp/badmir.fa"
expect_error "miRNA longer than 56 nt is rejected" "too long" "$tmp/long.fa" "$edge"
expect_error "miRNA shorter than 9 nt is rejected" "too short" "$tmp/short.fa" "$edge"
expect_error "miRNA with an invalid letter is rejected" "bad_letter" "$tmp/badmir.fa" "$edge"
expect_error "-T abc is rejected" "-T" "$mir" "$edge" -T abc
expect_error "empty -T is rejected" "-T" "$mir" "$edge" -T ""
expect_error "-se below 8 is rejected" "8" "$mir" "$edge" -se 6
expect_error "one input file is rejected" "two input files" "$mir"
expect_error "three input files are rejected" "two input files" "$mir" "$edge" "$edge"

"$bin" -h > /dev/null 2>&1 && ok "-h exits with 0" || bad "-h exits with $?"
v=$("$bin" --version 2>/dev/null) && [ -n "$v" ] && ok "--version prints to stdout and exits with 0" \
  || bad "--version: exit $?, stdout [$v]"

[ "$fail" -eq 0 ] && echo "all edge case checks passed"
exit "$fail"
