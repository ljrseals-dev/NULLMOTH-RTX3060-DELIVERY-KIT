#!/bin/sh
set -u
ROOT=${1:-"$(pwd)"}
cd "$ROOT" || exit 2
PASS=0
FAIL=0
MISSING=0
run_py() {
  f=$1
  if [ ! -f "$f" ]; then echo "NOT RUN (missing): $f"; MISSING=$((MISSING+1)); return; fi
  echo "RUN: python3 $f"
  if python3 "$f"; then PASS=$((PASS+1)); else rc=$?; echo "FAIL ($rc): $f"; FAIL=$((FAIL+1)); fi
}
for f in \
  tools/test_fb_edid_override.py \
  tools/test_fb_color.py \
  tools/test_fb_scaler_limit.py \
  tools/test_fb_timing_budget.py \
  tools/test_fb_displayid_raster_offer.py \
  tools/test_iop_flip_gate.py \
  tools/test_iop_flip_outcome.py \
  tools/test_flip_latch_counters.py \
  tools/test_flip_asleep.py \
  tools/test_flip_cache_epoch.py
do run_py "$f"; done
printf '\nSummary: PASS=%s FAIL=%s NOT_RUN=%s\n' "$PASS" "$FAIL" "$MISSING"
[ "$FAIL" -eq 0 ] && [ "$MISSING" -eq 0 ]
