# Day 4 — AXI4-Lite/APB Bridge 功能仿真测试报告

**测试日期**：2026-12-10  
**环境**：WSL2 Ubuntu / Icarus Verilog (`iverilog -g2012 -Wall`, `vvp`) / GTKWave  
**DUT**：ZipCPU `axil2apb.v` + `skidbuffer.v`  
**参数**：AXI 地址32位、数据32位、`OPT_OUTGOING_SKIDBUFFER=0`  
**结果**：9/9 用例在用户本地实际运行 PASS（非独立复现）；F-01 的部分人工波形描述待核实。

## 测试矩阵

| 用例 | 主要刺激 | 预期检查 | 结果 |
|---|---|---|---|
| E-01 | 上电复位、释放 | AXI AW/W/AR READY可用；B/R VALID=0；APB空闲 | PASS |
| E-02 | AWADDR=0x4，后发 WDATA=0x12345678 | 写入 mem[1]，BRESP=OKAY；写/响应累计1/1 | PASS |
| E-03 | 先 WDATA=0xCAFEBABE，后 AWADDR=0x8 | 写入 mem[2]；累计写/响应2/2 | PASS |
| E-04 | AWADDR=0xC 与 WDATA=0xDEADBEEF 并行发起 | 写入 mem[3]；累计写/响应3/3 | PASS |
| E-05 | AWADDR=0x0，WDATA=0x55AA33CC，`wait_cycles=5` | 5个ACCESS等待沿；第6沿PREADY=1；mem[0]正确；累计4/4 | PASS |
| E-06 | AWADDR=0x4，WDATA=0xA1B2C3D4，`wait_cycles=0`，BREADY背压5拍 | BRESP稳定、握手完成；mem[1]正确；累计5/5 | PASS |
| E-07 | ARADDR=0x4，`wait_cycles=3`，RREADY背压5拍 | RDATA=0xA1B2C3D4，RRESP=OKAY；读/响应累计1/1 | PASS |
| E-08 | 非法写地址0x10，WDATA=0xDEADBEEF，`wait_cycles=1` | BRESP=SLVERR(2'b10)；mem[0]仍为0x55AA33CC；累计写/响应6/6 | PASS |
| E-09 | 写地址0x8，数据0x0BADC0DE；同时读地址0x4，`wait_cycles=3` | mem[2]正确；读回0xA1B2C3D4；写/响应7/7；读/响应2/2；pending清零 | PASS |

## 关键累计计数

| 测试完成后 | APB 写完成 | AXI B 握手 | APB 读完成 | AXI R 握手 |
|---|---:|---:|---:|---:|
| E-06 | 5 | 5 | 0 | 0 |
| E-07 | 5 | 5 | 1 | 1 |
| E-08 | 6 | 6 | 1 | 1 |
| E-09 | 7 | 7 | 2 | 2 |

**解释**：E-08 的非法写访问返回 SLVERR，但 APB ACCESS 已完成且 AXI B 响应已握手，因此计数仍增加；只是按模拟外设规则阻止写入 `apb_mem`。

## 本地终端最后一次运行摘要

```text
warning: Some design elements have no explicit time unit and/or
         time precision.
tb/day4/tb_axil2apb.sv:327: warning: @* is sensitive to all 4 words in array 'apb_mem'.
VCD info: dumpfile build/tb_axil2apb.vcd opened for output.
[PASS] E-01 reset smoke test
[PASS] E-02 test
[RUN] E-03 W before AW
[PASS] E-03 W before AW
[RUN] E-04 AW/W simultaneous
[PASS] E-04 AW/W simultaneous
[RUN] E-05 APB wait cycles
[PASS] E-05 APB wait cycles
[RUN] E-06 BREADY backpressure
[PASS] E-06 BREADY backpressure
[RUN] E-07 RREADY backpressure
[PASS] E-07 RREADY backpressure
[RUN] E-08 PSLVERR test
[PASS] E-08 PSLVERR test
[RUN] E-09 Read/Write arbitration
[PASS] E-09 Read/Write arbitration
tb/day4/tb_axil2apb.sv:866: $finish called at 1120000 (1ps)
```

来源：用户提供的本地编译、仿真终端日志。未在另一台机器上独立复现。

## F-01 波形审核状态

- **E-05**：用户人工报告 ACCESS 阶段 `PREADY=0` 持续5个周期；与自动化检查一致。
- **E-07**：Testbench `recv_r()` 对 RREADY=0 期间的 RVALID/RDATA/RRESP 检查获得 PASS。用户口述使用了 AR 通道名称且数据拼写与预期不同，手工波形复核仍待核实。
- **E-09**：用户报告读写均完成，且总线计数与返回值自动检查 PASS；未提供仲裁先后顺序的独立波形截图。

## 结论与边界

本次在受控单事务环境中完成 AW/W 顺序、APB 等待、B/R 背压、错误响应和读写并发的9组定向仿真。**PASS 表示上述已实现检查未发现错误，不表示已经实现完整 AXI/APB 协议覆盖。** 后续可补同沿握手精确断言、多笔 outstanding、仲裁公平性与随机压力测试。