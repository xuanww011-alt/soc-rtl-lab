#!/usr/bin/env bash
set -euo pipefail
mkdir -p upstream reports
if [ ! -d upstream/wb2axip/.git ]; then
  git clone https://github.com/ZipCPU/wb2axip.git upstream/wb2axip
fi
if [ ! -d upstream/verilog-axi/.git ]; then
  git clone https://github.com/alexforencich/verilog-axi.git upstream/verilog-axi
fi
{
  echo "ZipCPU/wb2axip: $(git -C upstream/wb2axip rev-parse HEAD)"
  echo "alexforencich/verilog-axi: $(git -C upstream/verilog-axi rev-parse HEAD)"
} | tee reports/UPSTREAM_COMMITS.txt
printf '\n请把这两个 SHA 固定写入 README，并保留上游许可证。\n'
