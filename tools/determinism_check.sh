#!/usr/bin/env bash
# determinism_check.sh: the M1 exit check (GDD §13.1): the same board and seed
# must give the same result every time, headless. Plays the autotest's full
# wave set RUNS times (default 100) split over PROCS parallel Godot processes
# (default 4; each plays RUNS/PROCS repeats and fails itself on any in-process
# difference), then compares every process's checksum. Exit 0 = all identical.
#
# Env: GODOT (binary, default /home/user/tools/godot/Godot_v4.3-stable_linux.x86_64),
#      RUNS (100), PROCS (4), SEED (1), BOARD (default), WAVES (10).
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/home/user/tools/godot/Godot_v4.3-stable_linux.x86_64}"
RUNS="${RUNS:-100}"; PROCS="${PROCS:-4}"; SEED="${SEED:-1}"; BOARD="${BOARD:-default}"; WAVES="${WAVES:-10}"
PER=$(( (RUNS + PROCS - 1) / PROCS ))
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
for i in $(seq 1 "$PROCS"); do
  timeout 600 "$GODOT" --headless -- --autotest --seed="$SEED" --board="$BOARD" --waves="$WAVES" --repeat="$PER" > "$TMP/run$i.log" 2>&1 &
done
FAIL=0
wait || FAIL=1
for i in $(seq 1 "$PROCS"); do
  if grep -qE "SCRIPT ERROR|ERROR:|WARNING:|MISMATCH" "$TMP/run$i.log" || ! grep -q "identical=yes" "$TMP/run$i.log"; then
    echo "process $i failed:"; cat "$TMP/run$i.log"; FAIL=1
  fi
done
SUMS="$(grep -h '^checksum=' "$TMP"/run*.log | sort -u)"
echo "runs=$(( PER * PROCS )) seed=$SEED board=$BOARD waves=$WAVES distinct_checksums=$(echo "$SUMS" | grep -c . || true)"
echo "$SUMS"
if [ "$FAIL" -ne 0 ] || [ "$(echo "$SUMS" | grep -c .)" -ne 1 ]; then
  echo "DETERMINISM CHECK FAILED"; exit 1
fi
echo "DETERMINISM CHECK PASS"
