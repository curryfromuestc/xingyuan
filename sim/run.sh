#!/usr/bin/env bash
# Reproduce all functional regressions via the hardware-debug-skill VCS runner.
# Usage:  ./sim/run.sh            # run basic + ooo, all PIPE_STAGES
#         ./sim/run.sh basic 2    # run one target/stage
set -euo pipefail

PROJ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL="${HW_DEBUG_SKILL:-$HOME/code/hardware-debug-skill}"
CLI="python $SKILL/scripts/hw_debug_cli.py"

run_one() {                       # $1=basic|ooo  $2=PIPE_STAGES
  local kind="$1" p="$2" top flist
  if [ "$kind" = basic ]; then top=tb_mac_unit;     flist="$PROJ/sim/flist_basic.f"
  else                          top=tb_mac_unit_ooo; flist="$PROJ/sim/flist_ooo.f"; fi
  local opts=(--vcs-opt=-timescale=1ns/1ps)
  [ "$p" -ne 1 ] && opts+=(--vcs-opt=+define+PIPE_STAGES="$p")
  echo "=== $kind PIPE_STAGES=$p ==="
  (cd "$SKILL" && $CLI vcs-sim \
      --filelist "$flist" --top "$top" \
      --work-dir "$PROJ/sim/work_${kind}_p${p}" \
      --out-fsdb "${kind}_p${p}.fsdb" "${opts[@]}")
  grep -E '====|TEST (PASSED|FAILED)' "$PROJ/sim/work_${kind}_p${p}/sim.log"
}

if [ $# -eq 2 ]; then run_one "$1" "$2"; exit 0; fi
for k in basic ooo; do for p in 1 2 3; do run_one "$k" "$p"; done; done
