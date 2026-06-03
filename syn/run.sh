#!/usr/bin/env bash
# Reproduce the DC synthesis PPA sweep via the hardware-debug-skill DC runner.
# Maps against DC's shipped lsi_10k.db (no external PDK). Reports land in
# syn/run_<top>/reports/{timing,area,qor}.rpt.
# Usage:  ./syn/run.sh [PERIOD_NS]      default period 5.0
set -euo pipefail

PROJ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL="${HW_DEBUG_SKILL:-$HOME/code/hardware-debug-skill}"
CLI="python $SKILL/scripts/hw_debug_cli.py"
PERIOD="${1:-5.0}"

for TOP in mac_basic_p1 mac_basic_p2 mac_basic_p3 mac_ooo_p1 mac_ooo_p2 mac_ooo_p3; do
  echo "=== synth $TOP @ ${PERIOD}ns ==="
  (cd "$SKILL" && $CLI dc-synth \
      --filelist "$PROJ/sim/flist_syn.f" \
      --top "$TOP" --clock-port clk --clock-period "$PERIOD" \
      --target-lib lsi_10k.db \
      --work-dir "$PROJ/syn/run_$TOP")
  grep -E 'Critical Path Length|Critical Path Slack|Total Negative Slack|Cell Area:' \
      "$PROJ/syn/run_$TOP/reports/qor.rpt"
done
