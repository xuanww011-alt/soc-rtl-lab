PYTHON ?= python3
IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
UPSTREAM_BRIDGE ?= upstream/wb2axip
BUILD := build

.PHONY: help env model fetch bridge-elaborate router-parse test-router dma-parse synth-router clean
help:
	@printf 'make env              检查工具\n'
	@printf 'make model            运行 Python Burst/地址黄金模型测试（即时可用）\n'
	@printf 'make fetch            克隆上游并记录 Commit (需要联网)\n'
	@printf 'make bridge-elaborate 仅检查开源 AXI-Lite/APB bridge 源码能展开\n'
	@printf 'make router-parse     仅编译尚未完成的 Router 骨架\n'
	@printf 'make test-router      Day5 自己实现 Router 后运行，初始预期 FAIL\n'
	@printf 'make dma-parse        仅检查尚未完成的 DMA 骨架\n'
	@printf 'make synth-router     Day5 后的通用 Yosys 综合统计\n'

env:
	bash scripts/env_check.sh
model:
	$(PYTHON) -m unittest discover -s reference -p 'test_*.py' -v
fetch:
	bash scripts/fetch_sources.sh
$(BUILD):
	mkdir -p $(BUILD)
bridge-elaborate: | $(BUILD)
	@test -f $(UPSTREAM_BRIDGE)/rtl/axil2apb.v || (echo '先执行 make fetch 下载上游' && exit 1)
	$(IVERILOG) -g2012 -Wall -s axil2apb -o $(BUILD)/axil2apb.vvp \
		$(UPSTREAM_BRIDGE)/rtl/axil2apb.v $(UPSTREAM_BRIDGE)/rtl/skidbuffer.v
	@echo '[PARSE PASS] bridge elaborated; not a protocol test'
router-parse: | $(BUILD)
	$(IVERILOG) -g2012 -Wall -s apb3_window_router -o $(BUILD)/router.vvp rtl/apb3_window_router.sv
	@echo '[PARSE PASS] router syntax only; TODO logic is incomplete'
test-router: | $(BUILD)
	$(IVERILOG) -g2012 -Wall -s tb_router -o $(BUILD)/tb_router.vvp rtl/apb3_window_router.sv tb/tb_router.sv
	$(VVP) $(BUILD)/tb_router.vvp

dma-parse: | $(BUILD)
	$(IVERILOG) -g2012 -Wall -s mm2s_dma -o $(BUILD)/mm2s_dma.vvp rtl/mm2s_dma.sv
	@echo '[PARSE PASS] dma skeleton syntax only; no functional claim'
synth-router: | $(BUILD)
	$(YOSYS) -Q -T -l $(BUILD)/router_yosys.log -p 'read_verilog -sv rtl/apb3_window_router.sv; hierarchy -top apb3_window_router; synth -top apb3_window_router; stat'
clean:
	rm -rf $(BUILD)
