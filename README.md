# Day 1 独立工作区版

**建议新路径：`~/projects/soc-rtl-lab`，不解压进旧 `apb-uart-14d`。**
详细执行见 `docs/WORKSPACE_README.md` 和 `docs/day1_tasks.md`。

# APB-UART → AXI-Lite/APB + MM2S DMA：14 天升级实验包

> 适用：用户已有 `~/projects/apb-uart-14d` 及通过的 Day1–Day12 RTL；此包只是一套独立工作区，**不覆盖**原来的 `rtl/`、`tb/`、`day*.mk`。
>
> 版本：2026-12-04。上游不随包重新分发，第一次 `git clone` 时请记录提交哈希。所有测试必须在你的 WSL2 环境自行执行；本包不宣称已做 HDL 仿真。

## 原始方案：如果你选择安装到旧项目

在 WSL：

```bash
cd ~/projects/apb-uart-14d
mkdir -p upgrade_14d
# 如果 Windows 下载到 Downloads：
unzip -n /mnt/c/Users/你的Windows用户名/Downloads/apb-uart-soc-14d-kit.zip -d upgrade_14d
cd upgrade_14d
make help
make model                     # Python 参考模型：无需 HDL 工具
make env                       # 检查可用工具，不安装任何东西
bash scripts/fetch_sources.sh # clone ZipCPU + alexforencich 并记录实际 commit
make bridge-elaborate          # 单纯 elaboration，非功能验证
make test-router               # Day 5 留给你实现：初始预期 FAIL
```

> 解压 ZIP 内部就是本目录内容，不含 `upgrade_14d/` 外层。Windows 用户名请替换。也可在 VS Code 直接打开该目录。

## 设计主线

- **保留**旧 APB-UART（单时钟、APB3 风格、paddr[7:0]、零等待、8N1、TX FIFO）。
- **复现** `ZipCPU/wb2axip` 的 `rtl/axil2apb.v`（依赖 `rtl/skidbuffer.v`）；它输出 APB4 风格 PSTRB/PPROT，不可直接忽略部分写。
- **自己实现** `apb3_window_router`：全地址译码、窗口隔离、WSTRB 本项目限制、错误向 AXI 响应传播。
- **自己实现** `mm2s_dma`：单时钟、32 位 AXI4 AR/R，只读、single-outstanding、INCR 1–16 beats，自动 4KB 分段，AXI-Stream 输出。
- **新增** APB DMA 配置寄存器：SRC_ADDR、LENGTH_BEATS、START、STATUS；由 AXI-Lite→APB Bridge 配置。
- **验证** AXI-Lite→APB→UART 与 APB→DMA→AXI4 SRAM→AXI-Stream 两条路；不要把 DMA 输出直连 UART 当成必做。

## 两周的硬性边界

- 只实现 MM2S、32 位对齐、单个未完成 Burst；AXI4 AW/W/B、非对齐与多 ID 不做。
- AXI4 每个 INCR Burst 长度不超过 16 beats，且不跨 4KB；ARLEN = beats - 1。
- AXI-Stream 最终整个 DMA 描述符完成才拉 TLAST，跨 Burst 时 TLAST=0；TKEEP=4'b1111。
- RRESP!=OKAY 时锁存错误，**仍然完成当前已发出的读 Burst**；如何处理错误数据（默认不送 AXIS）必须在实施时确定并加入测试。
- 读端和 Stream 端需分别遵循 `VALID && READY` 握手，背压期间载荷保持稳定。
- APB3 适配策略：对本项目无字节写掩码寄存器，仅允许 `WSTRB=4'b1111` 的写入；其他写入报 `PSLVERR` 且无副作用。这是**项目自定约束**，不是 AXI4-Lite 通用强制要求。

## 目录

```text
upgrade_14d/
  README.md
  Makefile
  docs/
    00_scope_map.md            # 系统结构、地址地图、接口协议
    01_day_by_day.md           # 14 日任务、门槛与复盘
    02_verification_strategy.md # 验证矩阵与分层方法
    03_resume_and_interview.md # 报告与面试检查清单
    04_resources.md           # 原始资料链接与许可
    test_matrix.csv           # 逐项标记 NOT_RUN/PASS/FAIL
  reference/
    burst_plan.py             # 可运行的 AXI4 Burst 黄金模型
    apb_policy.py             # 适配器地址/写掩码黄金规则
    test_reference.py         # Python 标准库单元测试
  rtl/
    apb3_window_router.sv     # Day5 编码骨架（TODO，测试初始失败）
    mm2s_dma.sv              # Day8-11 编码骨架（TODO）
  tb/
    tb_router.sv              # 地址/掩码/错误响应定向测试
  scripts/
    fetch_sources.sh          # 克隆开源基线，记录 commit
    env_check.sh              # 工具版本
  reports/                    # 填写回归/综合对比，不放虚构成绩
```

## 一周没通过怎么办？

第 7 天的**硬门槛**是 AXI-Lite→APB→UART 实际端到端 PASS（或独立 bridge+router PASS + 清楚标注集成未完成）。如果 Day 8 仍未通过，不应为了赶 DMA 而无视 Bug；可优先做项目 A 的验证闭环，DMA 作为后续补充。保持工程可信比堆功能重要。

## 许可证与归属

只将上游源码视作参考或独立依赖，Git 提交必须区分 upstream / 个人作品。`wb2axip` 为 Apache-2.0；旧 `verilog-axi` 为参考实现，已明确废弃由 Taxi 继承，Taxi 使用 CERN-OHL-S-2.0 / 商业双许可。公开发布前遵循对应许可证并保留作者版权声明。
