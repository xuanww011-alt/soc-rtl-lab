# 04｜学习与开源来源（2026-12-04 核对）

**先看中文建立术语，再看作者源码，最后对照规范。**

| 建议日 | 资料 | URL | 读什么 |
|---|---|---|---|
| 1–2 | AXI4-Lite 中文学习 | https://github.com/Ericchenbang/AXI_Learning/blob/master/AXI4_Lite.md | 五通道信号与握手 |
| 1–2 | 中文 AXI 总线总结 | https://github.com/lizhirui/AXI_spec_chinese/blob/main/AXI%E6%80%BB%E7%BA%BF%E6%80%BB%E7%BB%93.md | Burst、4KB、读写响应 |
| 1–3 | ZipCPU AXI Handshaking Rules | https://zipcpu.com/blog/2021/08/28/axi-rules.html | VALID/READY 约束 |
| 2–4 | ZipCPU Skid Buffer | https://zipcpu.com/blog/2019/05/22/skidbuffer.html | 弹性缓冲与背压 |
| 2–7 | ZipCPU AXIL2APB | https://github.com/ZipCPU/wb2axip/blob/master/rtl/axil2apb.v | 桥的源码，Apache-2.0 |
| 2–7 | ZipCPU SkidBuffer RTL | https://github.com/ZipCPU/wb2axip/blob/master/rtl/skidbuffer.v | 桥模块依赖 |
| 8–12 | verilog-axi DMA read reference | https://github.com/alexforencich/verilog-axi/blob/master/rtl/axi_dma_rd.v | 只读 DMA 思路；旧库已不维护 |
| 8–12 | verilog-axi cocotb test | https://github.com/alexforencich/verilog-axi/blob/master/tb/axi_dma_rd/test_axi_dma_rd.py | 测试用例思路 |
| 8–14 | cocotbext-axi | https://github.com/alexforencich/cocotbext-axi | 可选高级 Python BFM |
| 12–14 | Yosys synthesis docs | https://github.com/YosysHQ/yosys/blob/main/docs/source/getting_started/example_synth.rst | 综合与统计 |
| 后续 | Taxi（后继项目） | https://github.com/fpganinja/taxi | 现代 SV / Cocotb；注意 CERN-OHL-S-2.0 |

Arm AXI 公开规范参考：`https://documentation-service.arm.com/`，查阅 IHI 0022 AXI4/AXI4-Lite 章节；正式准确性以标准文件优先。

**许可：** wb2axip 是 Apache-2.0；verilog-axi README 已声明 deprecated，被 Taxi 取代；Taxi 有强互惠开源条款与商业许可。学习时可以阅读与运行这些项目，但发布自己的改动时必须遵守各自许可，并明确源码归属。
