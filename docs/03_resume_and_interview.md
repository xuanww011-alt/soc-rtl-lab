# 03｜工程交付与面试检查清单

## 输出材料（必须能被面试官复现）

- LICENSE/UPSTREAM.md：原始仓库网址、实际 commit SHA、许可证、本人修改文件列表。
- 结构图：CPU BFM → AXI-Lite Bridge → APB UART/DMA CFG；DMA → AXI4 SRAM → AXIS sink。
- 简化规格书：支持/不支持什么，地址映射，错误及复位语义。
- Testplan+结果：测试 ID、输入、预期、结果、脚本和 seed；至少保存一个 BUG 报告（问题、波形、修复）。
- `readme.md` 一键命令与工具版本；Yosys/Verilator/Icarus 日志；背压与 4KB 边界 VCD 截图。
- 基线与改进对比表：cells/FF，吞吐 beats/cycle，Latency cycles；无真实测量不要填虚假数值。

## 自答 12 个校招追问

1. AXI4-Lite 的 AW/W 为什么解耦？写响应什么时候产生？
2. BVALID=1、BREADY=0 时 BRESP 变化会造成什么问题？
3. Skid Buffer 与 FIFO 有什么区别？为什么可能需要一拍缓存？
4. 通过桥写 UART TXDATA，AXI BRESP=OKAY 等于字节发送完成吗？
5. APB 的 SETUP 与 ACCESS 区别？为什么等待时必须稳住地址/数据？
6. 为什么不能将 32 位 PADDR 直接截断成 8 位送 UART？
7. 如何应对 APB3 UART 不支持 PSTRB？你选择的行为是协议强制还是项目约束？
8. AXI4 ARLEN=7 代表多少个 beats？ARSIZE=2 代表多少字节？
9. DMA 一次搬运从 0x80000FFC 开始 2 个 32-bit beats，AR 应拆成几段？
10. 读数据遇到 RRESP 错误，能否立即结束已发出的 burst？
11. TREADY=0，TVALID=1 的输出寄存器可以更新吗？
12. 如何证明 2-entry buffer 真的改善了吞吐，而不是只增加寄存器？

## 三分钟答辩建议（只基于真实成果）

- 0:00–0:30 项目目标及为什么从 APB-UART 扩展至控制面+数据面。
- 0:30–1:15 AXI-Lite→APB 桥的五通道、Skid Buffer 与 APB3 适配策略。
- 1:15–2:00 DMA AR/R Burst、4KB 分段、AXIS 背压/缓存。
- 2:00–2:35 测试计划、独立 monitor+scoreboard、随机 seed 与 Bug。
- 2:35–3:00 基线/改进综合与延迟对比、已知限制。

## 简历写法限制

可以写**自己确实实现、运行、测量的部分**。开源直接复现要写清出处；Bridge 自己做的修改要用 Git diff 证明。不可写未实现的双向 DMA、工艺库 PPA、商业 VCS、UVM 或“流片经验”。
