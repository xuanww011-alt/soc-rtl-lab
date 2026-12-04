#!/usr/bin/env bash
set -u
for tool in python3 git iverilog vvp gtkwave verilator yosys; do
  if command -v "$tool" >/dev/null 2>&1; then
    echo "[OK] $tool -> $(command -v "$tool")"
  else
    echo "[MISSING] $tool (install if needed for the associated tasks)"
  fi
done
printf '\nSource checkout: '
if [ -f upstream/wb2axip/rtl/axil2apb.v ]; then echo 'ready'; else echo 'not cloned yet'; fi
