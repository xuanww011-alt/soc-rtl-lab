#!/usr/bin/env bash
# Run from the soc-rtl-lab root after extracting the starter ZIP.
# Usage: bash scripts/bootstrap_day1.sh [path-to-existing-apb-uart-project]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OLD="${1:-$HOME/projects/apb-uart-14d}"
cd "$ROOT"
mkdir -p upstream ip/apb_uart/rtl ip/apb_uart/tb reports build wave docs/day1
if [[ -d "$OLD/rtl" ]]; then
  shopt -s nullglob
  files=("$OLD"/rtl/*.sv "$OLD"/rtl/*.v)
  if (( ${#files[@]} )); then
    for file in "${files[@]}"; do
      dst="ip/apb_uart/rtl/$(basename "$file")"
      if [[ ! -e "$dst" ]]; then cp -p "$file" "$dst"; fi
    done
    echo "[OK] Copied personal APB-UART RTL into ip/apb_uart/rtl (no overwrite)"
  else
    echo "[WARN] Could not find .sv/.v files in $OLD/rtl"
  fi
else
  echo "[WARN] Old project $OLD not found; copy your proven RTL into ip/apb_uart/rtl later"
fi
if [[ ! -d .git ]]; then git init -b main >/dev/null 2>&1 || git init >/dev/null; fi
if [[ -d .git ]]; then echo "[OK] Local Git initialized / preserved"; fi
printf '%s\n' "Next: make env; make model; git clone https://github.com/ZipCPU/wb2axip.git upstream/wb2axip; make bridge-elaborate"
