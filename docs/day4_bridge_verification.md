# Day 4 — AXI4-Lite to APB Bridge 独立功能验证

> SoC RTL Lab · Day 04/14  
> 日期：2026-12-10  
> DUT：ZipCPU `wb2axip/rtl/axil2apb.v`（与其依赖的 `skidbuffer.v`）  
> 状态：E-01～E-09 **Icarus Verilog 仿真全部 PASS**；手工波形核对仍有两处待确认事项。

## 1. 验证目标与范围

不修改上游 Bridge RTL，通过一个独立的 SystemVerilog Testbench 验证：

- AXI-Lite AW、W 通道独立握手、任意先后到达与同周期发送；
- Bridge 输出 APB SETUP、ACCESS 与 `PREADY` 等待保持行为；
- AXI B/R 响应的有效性、返回数据和背压保持；
- `PSLVERR` 到 AXI `SLVERR` 的映射；
- 读写请求同时存在时，两笔事务均能完成、无丢失和重复。

本次使用 `C_AXI_ADDR_WIDTH=32`、`C_AXI_DATA_WIDTH=32`、`OPT_OUTGOING_SKIDBUFFER=0`。不包含输出 Skid Buffer 开启情况下的回归、完整随机压力测试及形式验证。

## 2. 验证环境结构

```text
AXI Master BFM (TB)
   | AW/W/AR 请求、B/R READY
   v
ZipCPU axil2apb (DUT, AXI-Lite Slave / APB Master)
   | PSEL/PENABLE/PADDR/PWRITE/PWDATA/PWSTRB
   v
APB Slave Model (TB)
   | PREADY/PRDATA/PSLVERR
   +-- apb_mem[0:3]：4 × 32-bit 寄存器

AXI Input Monitor + APB Monitor + B/R Scoreboard (TB)
   采集握手、比较地址/数据/响应、累计事务计数
```

### 2.1 AXI Master BFM

- `send_aw(addr)`：下降沿驱动 AW；上升沿等待 AWVALID/AWREADY 握手；后续下降沿撤销 VALID。
- `send_w(data, strb)`：独立驱动 WDATA/WSTRB/WVALID，按 WVALID/WREADY 确认握手。
- `send_ar(addr)`：发起并等待 AR 通道握手。
- `recv_b(resp, stall_cycles)`：BREADY=0 时采样并检查 BVALID/BRESP 稳定性，最终握手检查响应码。
- `recv_r(data, resp, stall_cycles)`：RREADY=0 时检查 RVALID/RDATA/RRESP 稳定性，最终握手检查预期读数据和响应码。

上述 Task 适用于当前一次一笔事务的定向测试；不包含每个通道的独立超时，整体使用全局仿真超时保护。

### 2.2 APB Slave Model

- **等待控制**：`wait_cycles=0/1/3/5` 可配置；在 ACCESS 阶段每个 `PREADY=0` 的采样沿累计等待次数，达到要求后允许完成。
- **地址映射**：合法地址为 `0x0000/0x0004/0x0008/0x000C`，分别映射 `apb_mem[0]` 至 `apb_mem[3]`。
- **按字节写入**：仅在 `PSEL && PENABLE && PREADY && PWRITE && addr_valid` 时，按 `PWSTRB[b]` 更新对应 8 位字段。
- **组合读取**：按 `PADDR[3:2]` 选择32位寄存器；当前模型在读 ACCESS 完成条件成立时驱动有效 `PRDATA`。
- **错误响应**：对非法地址于 APB 完成沿产生 `PSLVERR=1`；非法写入不修改寄存器。

### 2.3 Monitor 与 Scoreboard

- AXI AW、W、AR 在各自的 `VALID && READY` 上升沿独立采集。
- APB 读/写事务仅在 `PSEL && PENABLE && PREADY` 成立时计为完成。
- 写路径比较 AXI AWADDR、WDATA、WSTRB 与 Bridge 输出 APB PADDR、PWDATA、PWSTRB。
- 读路径保存 APB PRDATA，检查 AXI RDATA；将 `PSLVERR` 转换为 `{PSLVERR, 1'b0}`，核对 RRESP/BRESP。
- `aw_seen/w_seen/ar_seen` 表示已捕获的请求；`b_pending/r_pending` 表示 APB 事务已完成但 AXI 响应未被消费。
- `apb_write_count/axi_b_count`、`apb_read_count/axi_r_count` 用于数量一致性检查。

**验证边界**：当前参考模型的 pending 标志只适合受控的少量未完成事务，不是完整的多事务队列；连续流水和复杂仲裁公平性尚未覆盖。

## 3. 定向测试覆盖

| 用例 | 场景 | 核心检查 | 实测 |
|---|---|---|---|
| E-01 | 复位冒烟 | 复位释放、总线空闲 | PASS |
| E-02 | AW 先于 W | APB 不提前启动、SETUP、写响应 | PASS |
| E-03 | W 先于 AW | 缓存写数据、地址配对、写响应 | PASS |
| E-04 | AW/W 并行发起 | SETUP、完成一次写事务 | PASS |
| E-05 | APB 等待5拍 | ACCESS 保持、PREADY 第6个采样沿完成、寄存器更新 | PASS |
| E-06 | BREADY 连续背压5拍 | BVALID/BRESP 稳定、B 响应握手 | PASS |
| E-07 | RREADY 连续背压5拍 | RVALID/RDATA/RRESP 稳定、读数据核对 | PASS |
| E-08 | 非法地址 `0x0010` | PSLVERR→SLVERR、无错误写入副作用 | PASS |
| E-09 | 读写请求并发 | 读写均完成、B/R 响应与计数 | PASS |

完整的参数、累计计数与测试日志见 `reports/day4_test_results.md`。

## 4. 关键时序理解

- **上升沿采样**：使用沿前 `VALID && READY` 判断握手、使用沿前 `PSEL && PENABLE && PREADY` 判断 APB 完成。
- **NBA 更新**：`<=` 非阻塞赋值安排的寄存器写入在同一仿真时刻 NBA 阶段生效；需要在更新后检查 `apb_mem`。
- **Task 返回时刻**：`send_aw/send_w/send_ar` 在握手后的下降沿撤销 VALID 并返回，返回时可能正好处于 APB SETUP；额外等待一个上升沿可能进入 ACCESS。
- **响应与访问完成不同步**：APB 完成后产生 AXI B/R 响应；`BREADY/RREADY=0` 时，应保存尚未消费的响应。

## 5. 波形人工检查记录（F-01）

已由测试者口述确认：

- E-05：`PREADY` 在 ACCESS 阶段准确等待5个采样周期。
- E-09：并发发起的读写请求能够完成（与仿真结果相符）。

**待确认的描述**：E-07 人工口述使用了 `ARREADY/ARVALID`，但 E-07 的响应背压应检查 **`RREADY=0`、`RVALID=1`、`RDATA/RRESP` 稳定**。口述数值 `AB2C3D4` 与测试中的预期 `A1B2C3D4` 不一致，需在 GTKWave 中按原始信号再核对。没有提供可独立审核的波形截图；因此不将该处标为人工波形复核完成。

## 6. 可复现步骤

在项目根目录执行：

```bash
mkdir -p build
iverilog -g2012 -Wall \
  -s tb_axil2apb \
  -o build/day4_axil2apb.vvp \
  upstream/wb2axip/rtl/skidbuffer.v \
  upstream/wb2axip/rtl/axil2apb.v \
  tb/day4/tb_axil2apb.sv
vvp build/day4_axil2apb.vvp
gtkwave build/tb_axil2apb.vcd
```

在用户本地 WSL2 Ubuntu 环境中，最后一次日志显示 E-01～E-09 全部 PASS，`$finish` 于 1,120 ns 触发。编译期间有上游模块缺少显式 timescale 以及 Icarus 的 `@*` 数组敏感性提示；它们未阻止本次仿真。

## 7. 后续改进（不属于 Day 4 必做）

- 扩展到多 outstanding 事务、队列化 Scoreboard 与独立协议 Checker。
- 显式断言 AW/W 同周期完成握手、验证读写仲裁轮换规则。
- 清理 `initial` 对 `M_APB_PREADY/PRDATA/PSLVERR` 的重复过程赋值。
- 将部分 `!=` 比较统一为四态严格比较 `!==`，并增加更细粒度超时。
- 补齐 E-07 波形核对截图，并保存 E-05/E-09 波形证据。