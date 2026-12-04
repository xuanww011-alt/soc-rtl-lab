# Day 1｜新工作区、工具基线、协议阅读、源码复现

## 今天的验收目标

- [ ] 新建与旧工程独立的 `~/projects/soc-rtl-lab`，旧工程未被修改。
- [ ] 工作区包含 `ip/apb_uart/rtl` 自己已验证 RTL 的快照。
- [ ] 检查 Git / Python / Make / Icarus / GTKWave / Verilator / Yosys 版本。
- [ ] `make model` 的 Python 参考模型单元测试全部通过。
- [ ] `upstream/wb2axip` 已克隆并记录 Commit SHA。
- [ ] `make bridge-elaborate` 通过（只表示语法展开，不代表验证通过）。
- [ ] 自己绘制三种 AXI-Lite 写事务时序：AW 先于 W、W 先于 AW、同时到达。
- [ ] 自己绘制 APB SETUP/ACCESS 以及有等待周期 PREADY=0 的时序。
- [ ] 能解释 VALID/READY、AW/W 解耦、BREADY 背压及为什么 AXI-Lite 不支持 Burst。
- [ ] Git 首次提交，记录上游 SHA 与环境版本。

## 建议时间分配（4.5 小时）

1. 30 分：隔离旧工程 + 新建 Git 工作区（只复制自己旧 RTL，不覆盖原文件）。
2. 30 分：检查工具，不存在的通过 apt 按需安装；检查 VS Code Remote WSL。
3. 75 分：学习 AXI-Lite 五通道，画 3 种 AW/W 到达顺序波形；理解 APB SETUP/ACCESS/PREADY。
4. 35 分：clone `wb2axip` 并执行 bridge elaboration；阅读 `axil2apb.v` 的接口部分。
5. 45 分：执行 Python 黄金模型，观察地址窗口与 4KB Burst 约束。
6. 35 分：写总结、5 道面试问答、Git 提交。

## 上游代码读法（Day 1 不需要通读所有 RTL）

- `rtl/axil2apb.v`：定位模块参数、AXI5通道、PSEL/PENABLE/PREADY/PSLVERR。
- `rtl/skidbuffer.v`：只读接口，能说出 input/output 的 valid/ready 方向。
- `rtl/axil2apb.v`：搜索 `write_grant` 和 `awskd_valid`/`wskd_valid`，形成 Day 2 问题清单。

## 5 道不看答案的检查题

1. AXI-Lite 五个通道分别负责什么？
2. AWVALID 先于 WVALID 到达，Bridge 可以立即发起 APB SETUP 吗？缺少什么？
3. 当 RVALID=1 && RREADY=0 时，RDATA 和 RRESP 要保持什么性质？
4. 为什么 APB 从 SETUP 进入 ACCESS，且 PREADY=0 时需保持访问阶段？
5. 当前 Bridge 编译成功是否意味着设计功能正确？为什么？

## 运行结果记录（自己填写）

- 旧 APB-UART Git SHA：
- 新 soc-rtl-lab Git SHA：
- ZipCPU 上游 Git SHA：
- Ubuntu 版本：
- iverilog 版本：
- verilator 版本：
- yosys 版本：
- Python 模型测试结果：
- Bridge elaboration 结果：
- 首次遇到的问题 / 如何修复：
