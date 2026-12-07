#!/bin/sh
# Tests for Quantum One-Liner Sprint —
# u-adzinsyariif-quantum-one-liner-sprint-fbe18676
# Verifies: single line, 1-280 chars, deterministic output,
# output matches line.txt, no personal information.
set -eu
cd "$(dirname "$0")"

fail=0
check() { # check <name> <command...>
  name="$1"; shift
  if "$@"; then echo "PASS: $name"; else echo "FAIL: $name"; fail=1; fi
}

LINE=$(cat line.txt)
LEN=$(wc -c < line.txt | tr -d ' ')
NLINES=$(grep -c '' line.txt || true)

check "line.txt exists and is non-empty" test -s line.txt
check "single line (exactly 1 line)" test "$NLINES" -eq 1
check "no trailing newline" test "$(tail -c 1 line.txt | wc -l | tr -d ' ')" -eq 0
check "132 chars, within 1-280 gate" test "$LEN" -le 280
check "char count is 132" test "$LEN" -eq 132
check "at least 1 char" test "$LEN" -ge 1
check "no newline characters in line" test "$(wc -l < line.txt | tr -d ' ')" -eq 0
check "mentions the quantum computer" grep -q "quantum computer" line.txt
check "mentions checking collapsing it" grep -q "the moment I checked" line.txt
check "punch lands at the end" grep -q "Schrodinger's invoice" line.txt

# Determinism: run main.ts twice, compare bytes
rm -rf /tmp/quantum-one-liner-out1 /tmp/quantum-one-liner-out2
MAKEFUN_OUTPUT_DIR=/tmp/quantum-one-liner-out1 node main.ts
MAKEFUN_OUTPUT_DIR=/tmp/quantum-one-liner-out2 node main.ts
check "main.ts run 1 produced entry.txt" test -s /tmp/quantum-one-liner-out1/entry.txt
check "two runs byte-identical" cmp -s /tmp/quantum-one-liner-out1/entry.txt /tmp/quantum-one-liner-out2/entry.txt
check "entry.txt matches line.txt byte-for-byte" cmp -s /tmp/quantum-one-liner-out1/entry.txt line.txt
check "entry.txt is 132 bytes" test "$(wc -c < /tmp/quantum-one-liner-out1/entry.txt | tr -d ' ')" -eq 132
check "entry.txt is a single line" test "$(grep -c '' /tmp/quantum-one-liner-out1/entry.txt)" -eq 1

# No personal information in the deliverable files (test.sh itself is
# excluded: it contains the search patterns as literals).
check "no email addresses in deliverables" sh -c '! grep -E "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}" line.txt main.ts README.md LICENSE BRIEF.md'
check "no home paths in deliverables" sh -c '! grep -F "/home/hatch" line.txt main.ts README.md LICENSE BRIEF.md'
check "no phone-like strings in deliverables" sh -c '! grep -E "1[0-9]{10}" line.txt main.ts README.md LICENSE BRIEF.md'

if [ "$fail" -eq 0 ]; then echo "ALL TESTS PASSED"; else echo "SOME TESTS FAILED"; exit 1; fi
