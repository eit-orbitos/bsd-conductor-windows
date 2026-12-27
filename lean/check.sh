#!/usr/bin/env bash
# SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
set -euo pipefail
cd "$(dirname "$0")"
export LC_ALL=C
src=../Paper_XX_R07_Supplement.zip
lean --version
lean --version | grep -Fq 'version 4.20.0,'
python3 -IB generate.py "$src" --check
python3 -IB build_bounds.py "$src" --check
sha256sum Poster.lean Bounds.lean generate.py build_bounds.py lean-toolchain check.sh
log=$(mktemp)
trap 'rm -f "$log"' EXIT
for file in Poster.lean Bounds.lean; do
    lean -s 65536 "$file" 2>&1 | tee -a "$log"
done
if grep -Eq 'sorryAx|sorry|warning:|error:' "$log"; then exit 1; fi
test "$(grep -c 'does not depend on any axioms' "$log")" = 16
test "$(grep -Fc 'depends on axioms: [propext]' "$log")" = 2
echo 'PASS 18 finite statements checked in Lean 4.20.0'
