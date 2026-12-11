# Changelog

## 3.12.0 (2026-12-11)

Changes from a pre-release code review. Results can differ from 3.11.12 for
some inputs; see "Changes to results" below.

### Changes to results

- **Targets written with U are now scanned.** Target sequences are converted
  from U to T when read. Before, seed patterns (written with T) never matched
  RNA-letter targets, so such files silently gave no sites.
- **Sites ending on the last nucleotide of a UTR are now reported.** They were
  skipped by an off-by-one in the site loop.
- **UTRs containing a character other than A, C, G, T or U are skipped with a
  warning**, in both the command line program and the dashboard. Before, such
  a UTR was only rejected when the character fell next to a seed match: the
  command line then stopped the whole run, and the dashboard skipped the UTR.
  Elsewhere in the sequence the character went unnoticed.
- **Whitespace inside sequences is ignored** by the command line program, as
  it already was by the dashboard.

### Command line

- miRNAs are checked before the run: only A, C, G, T or U, and 9 to 56 nt long
  (at least the seed end with `-se`). Problems stop the run with a message
  naming the miRNA, instead of the generic "Not a nucleotide!".
- Numeric options reject values that are not numbers (for example `-T abc` or
  an empty value) instead of reading them as 0.
- `-se` is documented and must be 8 or more.
- Exactly two input files are required.
- `-h`/`--help` and `--version` exit with code 0; `--version` prints to stdout.

### Dashboard

- Site rows, miRNA summary rows, sortable column headers and histogram bars can
  be used from the keyboard (Tab, then Enter or Space), and histogram bars have
  screen-reader labels.
- The skipped-sequence count no longer counts a UTR once per miRNA.
- WebAssembly files rebuilt for this version.

### Tests

- New: `tests/alphabet.sh`, `tests/edge_cases.sh`, `tests/regression.sh` (with
  reference outputs in `tests/data/ref`), `tests/wasm_match.js` (command line
  and WebAssembly give the same output), `make test`, and a GitHub Actions
  workflow that runs them on every push.
