# SoC RTL Lab

**AXI4-Lite / APB Bridge & DMA Subsystem — RTL Design and Verification**

基于 Verilog/SystemVerilog 的 SoC 数字前端设计与验证项目。在已有 APB-UART IP 的基础上，逐步实现 AXI-Lite/APB 总线桥适配、MM2S DMA 和存储数据搬运子系统。

## Architecture

`AXI4-Lite Master → AXI/APB Bridge → APB Decoder → APB-UART / DMA Registers`

`AXI4 Memory → MM2S DMA → FIFO → AXI-Stream`

## Features

- **APB-UART**：参数化同步 FIFO、UART TX、APB Slave。
- **AXI/APB Bridge**：基于 ZipCPU 开源 IP 复现，研究独立通道握手、Skid Buffer 和背压。
- **APB Address Router**：地址窗口译码、写掩码检查及错误响应（开发中）。
- **MM2S DMA**：AXI4 Burst、4KB 边界分段和 AXI-Stream 输出（开发中）。
- **Verification**：Icarus Verilog、Verilator、Python Reference Model、Yosys。

## Current Status

| Component | Status |
|---|---|
| APB-UART RTL | 已从原项目迁入 |
| Python Reference Model | 12/12 PASS |
| AXI-Lite/APB Bridge | 编译展开 PASS |
| APB Router | RTL 待实现 |
| MM2S DMA | RTL 待实现 |

> Bridge 编译通过不代表协议验证通过；尚未完成的功能不会标注为 PASS。

## Quick Start

在仓库根目录依次运行：

- `make env` — 检查工具链
- `make model` — 运行 Python 参考模型测试
- `make bridge-elaborate` — 检查开源 Bridge 编译展开（需先获取上游源码）

## Documentation

详细架构、验证计划和开发记录参见 [`docs/`](docs/)。

## References

- [ZipCPU/wb2axip](https://github.com/ZipCPU/wb2axip)
- [alexforencich/verilog-axi](https://github.com/alexforencich/verilog-axi)

第三方 IP 保留原作者版权及许可信息；原创 RTL 与测试代码独立管理。