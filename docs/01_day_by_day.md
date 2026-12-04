# 01｜14 天深度推进（每天 4–6 h，预计总计约 65 h）

## 第一周：AXI4-Lite / APB 外设控制面

| Day | 理解与阅读（60–90 min） | 动手与验收（其余时间） | 必须能回答的面试追问 |
|---|---|---|---|
| 1 | 复习 APB-UART 架构；读 AXI-Lite 五通道规则、VALID/READY | `make env`、`make model`；旧工程完整回归；clone 两个开源仓库并记录 SHA；画出 AW-first、W-first、AW/W same 时序 | AW/W 不同周期到达为何不能按 AWVALID&&WVALID 判断写入？ |
| 2 | 精读 `axil2apb.v` 端口与 `skidbuffer.v`；画控制状态图 | `make bridge-elaborate`；标注 3 个输入 skidbuffer、读写仲裁、APB PSEL/PENABLE 和 B/R 保持路径；输出源码分析.md | BREADY=0 时为什么不能覆盖 BRESP？ |
| 3 | 理解 Skid Buffer 与普通 FIFO 的区别；APB wait 时序 | 编写或改写 AXI-Lite BFM：AW 先到、W 先到、同时到；APB 延迟 PREADY 0/1/3/7 cycle；基线 DUT 自检 | 有 1 个未完成事务时为什么 READY 不能乱拉？ |
| 4 | 理解 AXI B/R 通道背压、错误传递、测试独立性 | 为开源 Bridge 增加 Scoreboard；BREADY/RREADY 延迟 0/5/20 cycle；随机 seed [1,7,19]；波形与日志 | 如何证明不丢事务、不重复响应？ |
| 5 | 对照原 APB3-UART 接口与桥输出 APB4 PSTRB | 独立完成 `rtl/apb3_window_router.sv` 四个 TODO，`make test-router` PASS；非法地址/非对齐/部分写/访问错误无副作用 | WSTRB 不全 1 时为什么不能简单丢弃它？ |
| 6 | 总线地址映射、写响应/串口帧的一致性 | 完整顶层 AXI-Lite→Bridge→Router→APB-UART；写 BAUD/CTRL/TXDATA 读 STATUS；UART 引脚黑盒 Monitor；DEPTH4/5 测试 | AXI-Lite 返回 OKAY 的 TXDATA 写为什么不等于 UART 已发完？ |
| 7 | 回顾 5 个通道与 APB 等待，整理所有 Bug | 旧 APB-UART 回归 + 新控制面回归；绘制架构图；保存 Pass Log/波形；写 3 分钟讲解提纲；Git checkpoint | 独立解释 AW/W 解耦、APB 等待、BRESP 背压及错误映射 |

**硬门槛 A**：在开始 DMA 之前，至少完成 AXI-Lite 桥独立功能验证和 APB-UART 端到端握手；如 Day7 未通过，优先修复，不为赶进度虚写成功。

## 第二周：AXI4 MM2S DMA 数据面 + 综合验证

| Day | 理解与阅读 | 动手与验收 | 面试追问 |
|---|---|---|---|
| 8 | AXI4 `ARLEN/ARSIZE/ARBURST/RLAST`、4KB 边界；对照 `axi_dma_rd.v` | `reference/burst_plan.py` 与单测；画 1-beat / 16-beat / 跨 4KB 的波形；定义 mm2s_dma FSM 及寄存器 | AXI4 与 AXI-Lite 哪个支持 Burst？为何 4KB 必须拆包？ |
| 9 | 数据面 AXI AR/R 握手、R 通道背压 | 独立完成 mm2s_dma 的单 Burst 基础：RDATA→1-entry AXIS 缓冲；先通过 1/4/16 beat 三组用例 | TREADY=0、RVALID=1 时如何保证不丢数据？ |
| 10 | Burst 计数、RLAST、最后一拍判定 | 实现 `remaining_beats`、连续多 Burst、4KB 分段；参考 Python golden model；对 `0x...FF0/FFC` 边界回归 | 为什么 ARLEN 设为 beats-1？TLAST 等不等于 RLAST？ |
| 11 | Buffer 深度与吞吐/资源权衡 | 将基线一拍弹性缓冲扩展为可配置 2-beat FIFO（或保留参考缓冲）；验证随机停顿 RREADY/TREADY、只计一次、无重排；性能对比 | FIFO 深度增加是否一定提高吞吐量？ |
| 12 | APB DMA 控制寄存器与总线分层 | 新建 DMA CFG REG，接入 router，AXI-Lite 配置 SRC/LEN/START；SRAM model→DMA→AXIS sink Scoreboard PASS；保留 UART 旧路径 | 配置通路和数据通路有什么区别？ |
| 13 | Testplan、Coverage、SVA、综合资源统计 | 方向测试 ≥12 场景；随机 seed=1/7/19、缓冲深度=1/2；生成日志；Yosys 对齐同脚本统计 cells/FF/MUX；比较周期延迟 | 如何证明改动有价值且没有引入协议错误？ |
| 14 | 模拟设计面试、二次开发归属与 README | 冻结版本和测试证据；完成 3min 介绍、5min 技术追问、简历两条项目内容；整理 Known Limitations | 如果给你更多时间，先支持 unaligned、双向 DMA 还是 CDC？为什么？ |

**硬门槛 B（两周及格）**：单 Burst + 背压 + 可复现 Scoreboard 必须工作；4KB 自动分段和 2-entry buffer 是正式目标，但若遇阻优先保持基线正确，标明未完成的扩展。

## 每天记录模板

```
Day / Date:
学懂的 3 个协议不变量:
今天阅读的源码行/模块:
新增代码及职责:
命令与 PASS/FAIL 原始输出:
一个最难的 Bug（根因+波形信号）:
下一步与未解决问题:
Git commit SHA:
```
