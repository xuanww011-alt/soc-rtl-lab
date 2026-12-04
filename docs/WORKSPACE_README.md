# 完全独立的 SoC RTL Lab 工作区

## 为什么不直接在旧 APB-UART 项目开发？

旧工程作为已经验证通过的稳定基线，避免日后新桥接器和 DMA 练习覆盖先前 RTL / Testbench。

## 安装

```bash
cd ~/projects
mkdir -p soc-rtl-lab
unzip -n /mnt/c/Users/<WindowsUser>/Downloads/soc-rtl-lab-day1-workspace.zip -d soc-rtl-lab
cd soc-rtl-lab
bash scripts/bootstrap_day1.sh ~/projects/apb-uart-14d
make env
make model
git clone https://github.com/ZipCPU/wb2axip.git upstream/wb2axip
printf 'ZipCPU/wb2axip %s\n' "$(git -C upstream/wb2axip rev-parse HEAD)" | tee reports/UPSTREAM_COMMITS.txt
make bridge-elaborate
code soc-rtl-lab.code-workspace
```

只需要在 Day 8 起研究 DMA 时，再运行 `git clone https://github.com/alexforencich/verilog-axi.git upstream/verilog-axi`。

## 目录结构

- `ip/apb_uart/rtl`: 自己旧工程已测试通过的 RTL 快照（脚本只复制，不修改原工程）
- `upstream/wb2axip`: 开源第三方依赖，本地保留独立 Git，主仓库忽略，记录 SHA
- `rtl`: 新写的 Router 和 DMA 练习骨架
- `tb`: 新写的 Testbench
- `reference`: Python 黄金模型
- `docs`: 规格、学习日记、测试矩阵
- `reports`: 实验和综合报告
- `build`: 生成物（.gitignore）

本工作区只准备文件和配置，不会把仓库创建到你的 GitHub，也不会自动公开代码。发布前请核对版权声明与无敏感内容。
