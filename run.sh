#!/usr/bin/env bash
# qcommhack: one brand, one week, the whole agent loop: detect -> route -> act (dry run) -> prove.
# Simulated brand data. Needs python3.11+ and git.
set -euo pipefail
cd "$(dirname "$0")"
OUT="out/run-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"

if [ ! -x .venv/bin/shelfguard ]; then
  python3 -m venv .venv
  .venv/bin/pip install -q "git+https://github.com/karnrajsinghchauhan/vendor-operator@v0.2.0"
fi
SG=.venv/bin/shelfguard

echo "== 1. DETECT + ROUTE: week 1 export"
$SG demo --out "$OUT/week1" >/dev/null
LEDGER="$OUT/week1/ledger.jsonl"
grep -m1 "found in" "$OUT/week1/statement.md"
grep -E "^\| sku" "$OUT/week1/statement.md" | cut -d'|' -f2,3,4,7,8

echo
echo "== 2. ACT: ad spend paused only where stock is out (dry run until a human approves)"
grep -m1 -A2 "^## Ad budget" "$OUT/week1/statement.md" | tail -1 | cut -d: -f1

echo
echo "== 3. PROVE: next week's export, one stockout left unfixed"
.venv/bin/python next_week.py "$OUT/week1/export" "$OUT/week2"
$SG recheck "$OUT/week2" --ledger "$LEDGER" --report "$OUT/recheck.md" >/dev/null
grep -m1 "resolved" "$OUT/recheck.md"

echo
echo "== 4. TRUST: ledger intact? then change one rupee figure and check again"
$SG verify "$LEDGER" | grep '"verified"'
cp "$LEDGER" "$OUT/tampered.jsonl"
python3 -c 'import sys;p=sys.argv[1];s=open(p).read();assert "66234" in s;open(p,"w").write(s.replace("66234","6623",1))' "$OUT/tampered.jsonl"
if $SG verify "$OUT/tampered.jsonl" | grep -q "\"verified\": true"; then echo "!! tamper NOT caught"; exit 1; fi
echo "tamper caught: the edited ledger fails verification"

echo
echo "Statements: $OUT/week1/statement.html and $OUT/recheck.md"
