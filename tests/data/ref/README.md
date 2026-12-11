# Reference outputs for tests/regression.sh

| | |
|---|---|
| Generated | 2026-12-11 |
| miRtherm version | 3.12.0 (`kVersion` in core/mirtherm.cpp) |
| Code | the 3.12.0 release commit |
| Command | `mirtherm tests/data/mir-956-3p.fa docs/example_utrs.fasta -energy -20 -T <T>` for T = 15, 25, 37 |

These files record what the program produced at that point, so any later
change in results is noticed. They are a baseline, not a validated truth.

When a change is meant to alter results (or the version number, which is in
each file's header), run `tests/regression.sh --update`, check the `git diff`
of these files, and update the table above.
