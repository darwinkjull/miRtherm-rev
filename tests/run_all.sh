#!/bin/sh
# Run every test. usage: make && tests/run_all.sh   (or: make test)
dir=$(dirname "$0")
fail=0
for t in alphabet.sh edge_cases.sh regression.sh; do
  echo "== $t"; sh "$dir/$t" || fail=1
done
echo "== wasm_match.js"; node "$dir/wasm_match.js" || fail=1
echo
[ "$fail" -eq 0 ] && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"
exit "$fail"
