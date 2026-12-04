# 02｜验证策略：不只是 PASS

## 独立数据流检查

- **APB-UART 控制面**：从 AXI-Lite Master BFM 的实际 `AW/W` 握手形成请求；APB Monitor 记录实际成功完成的写事务；UART Monitor 从 `uart_txd` 恢复帧；Scoreboard 比较顺序和值。必须区分 `AXI BRESP` 完成与 UART 发送完毕。
- **DMA 数据面**：SRAM 独立初始化固定 pattern，Reference Model 根据 `SRC_ADDR+4*i` 生成预期 32-bit 序列；AXIS sink 仅在 `TVALID&&TREADY` 时收录数据。不要偷看 DMA 内部寄存器作为唯一黄金标准。
- `ARLEN` 检查 `beats-1`；每笔 R burst 的 RLAST 应在第 `ARLEN+1` 个被接受 beat 拉高；`TLAST` 只在整个 DMA 描述符最后一拍。

## 场景分类

1. AXI-Lite 写：AW 先到、W 先到、同沿、BREADY 拉低。
2. AXI-Lite 读：AR 单次/连续，RREADY 拉低，读非法地址。
3. APB：PREADY 连续等待（独立 mock slave）；PADDR/PWRITE/PWDATA 必须稳定。
4. APB3 适配：地址解码、非对齐、全字节 WSTRB、部分/零写掩码拒绝无副作用。
5. DMA：1/4/16/17 beats；跨 4KB；TREADY 连续暂停；SRAM 插入 RVALID 气泡；RRESP 错误和复位中断。
6. 回归：seed 1/7/19，吞吐率测量在相同延时分布/相同脚本下比较不同 buffer 深度。

## 6 条容易漏掉的协议事实

- VALID=1 且 READY=0 时，有效数据/响应/地址保持不变，直到握手。
- AW 和 W 可独立握手，不保证同时到达。
- APB WAIT：PSEL=1，PENABLE=1，PREADY=0 期间控制稳定，事务只完成一次。
- AXI4 read burst 的 RLAST 不允许错误提前结束，无论后续 RREADY 如何。
- 4KB 边界要在发 AR 时分段，而不是到边界后才发现越界。
- 设计需要检查排队与完成：收到 `start` ≠ AXI 发出 AR ≠ SRAM 返回最后一拍 ≠ AXIS 输出最后一拍。

## 覆盖与综合

- `test_matrix.csv` 的 PASS 表示某个场景被运行且检查通过；它**不自动等于 SV covergroup 100%**。
- 测量 `throughput = accepted_stream_beats / observed_cycles`，明确 measured cycles 的起止；Latency 从 START 被接受到最终 TLAST 握手。
- Yosys 同工具版本、同优化脚本、同参数比较，公开 `stat`；无工艺库不能宣称真实 ASIC 面积/最高频率。
- 可以加 Icarus 过程式断言；SVA 使用支持的 Verilator/商用仿真器核验，不得把没执行的断言称作 PASS。
