# 00｜系统范围、地址地图与模块契约

## A. 控制面（CPU 使用 AXI4-Lite）

```
AXI-Lite Master BFM
        |
        v
ZipCPU axil2apb (AXI-Lite slave -> APB4-like master)
        |
        v
apb3_window_router  <--- 独立设计；不可仅截断完整地址
       / \
      /   \
 APB-UART  DMA CFG REG
 (旧工程)  (SRC/LEN/START/STATUS)
```

桥本身面向一个 APB 逻辑接口；多目标选择和设备响应多路复用在 router 内完成。旧 `apb_uart_top` `paddr` 只有 8 位，不能将 32 位地址直接截低 8 位再判合法性。桥输出还包含 `PSTRB`/`PPROT`，旧 APB-UART 不支持 PSTRB，先通过 router 的项目级限制再转发。

地址统一定义（均为完整 32 位总线地址）：

| 地址范围 | 外设 | 本地 offset | 备注 |
|---|---|---|---|
| 0x4000_0000–0x4000_00FF | APB-UART | addr[7:0] | 原寄存器映射：00 TXDATA，04 STATUS，08 BAUD，0C CTRL |
| 0x4000_1000–0x4000_10FF | DMA CFG | addr[7:0] | 自定义 DMA 配置 |
| 其他地址 | 未命中 | - | PREADY=1, PSLVERR=1（ACCESS 时有效） |

额外要求：地址必须 4 字节对齐；不允许异常写入引发下游侧 `PSEL`，禁止错误事务副作用。

DMA CFG（APB、32 位）建议：

| offset | register | 属性 | 行为 |
|---|---|---|---|
| 0x00 | SRC_ADDR | RW | 32 位源地址，4 字节对齐 |
| 0x04 | LENGTH_BEATS | RW | 1..4096 的 32-bit beats（初版可以收紧到 1..64） |
| 0x08 | CTRL | W | bit0 START 为写 1 脉冲，忙期间重复启动返回错误 |
| 0x0C | STATUS | R | bit0 BUSY，bit1 DONE，bit2 ERROR；DONE/ERROR 清零语义需文档化 |

注：CTRL 的默认值/START/STATUS 清除行为均是自定协议，不是 Arm 总线要求。

## B. 数据面（AXI4 Read + AXI Stream）

```
APB DMA CFG 
   | start/src_addr/length_beats
   v
mm2s_dma (AXI4 read master, AR + R channels)
   | ARADDR/ARLEN/ARSIZE/ARBURST + RDATA/RLAST/RRESP
   v
AXI4 SRAM model (仿真)
   |
   +-- AXI-Stream TDATA/TVALID/TREADY/TLAST --> Stream sink/Scoreboard
```

AXI4 read 端口：ARADDR[31:0]、ARLEN[7:0]、ARSIZE[2:0]=3'd2、ARBURST[1:0]=2'b01、ARVALID/ARREADY；RDATA[31:0]、RRESP[1:0]、RLAST、RVALID/RREADY。简化为单 ID、一次只允许一个未完成 Burst。

Stream：TDATA[31:0]、TVALID/TREADY、TLAST；可增加 TKEEP[3:0]=4'hF。本任务以 DMA 描述符结束为 TLAST，而不是每个 AXI Burst 结束。

限定时钟域：`pclk/clk` 共用一个时钟，没有 CDC。这两周不假装实现跨时钟域 FIFO。

## C. DMA 分段与缓冲契约

1. `beats_to_4k=(4096 - (addr & 4095))/4`，地址对齐且 4 字节/beat。
2. `burst_beats=min(remaining_beats, 16, beats_to_4k)`。
3. `ARLEN=burst_beats-1`，等 ARVALID&ARREADY 后等待 R 通道全部 beats。
4. **不能在 RVALID&& !RREADY 时改 RDATA、RRESP、RLAST**（由 Slave 负责），Master 必须避免对上游失去接收能力。
5. Stream 输出缓冲满时拉低 RREADY，不准丢数据或发重复数据。
6. 最后一个描述符 beat 产生 `TLAST=1`，其余为 0。
7. 错误 `RRESP` 与提前/缺失 `RLAST` 要能报错；对已发出的 read burst 必须收完，不能在总线上提早截断。
8. `reset` 时清空 VALID、busy、状态；只测试统一时钟域的复位语义。
