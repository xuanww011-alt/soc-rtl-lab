`timescale 1ns/1ps
`default_nettype none
module tb_router;
    reg psel=0, penable=0, pwrite=0;
    reg [31:0] paddr=0, pwdata=0;
    reg [3:0] pstrb=4'hf;
    wire [31:0] prdata;
    wire pready, pslverr, uart_sel, dma_sel;
    wire down_penable, down_pwrite;
    wire [7:0] down_addr;
    wire [31:0] down_wdata;
    reg [31:0] uart_rdata=32'hAABBCCDD, dma_rdata=32'h12345678;
    reg uart_ready=1, uart_err=0, dma_ready=1, dma_err=0;
    integer checks=0;

    apb3_window_router dut (
        .psel(psel), .penable(penable), .pwrite(pwrite),
        .paddr(paddr), .pwdata(pwdata), .pstrb(pstrb),
        .prdata(prdata), .pready(pready), .pslverr(pslverr),
        .uart_sel(uart_sel), .dma_sel(dma_sel),
        .down_penable(down_penable), .down_pwrite(down_pwrite),
        .down_addr(down_addr), .down_wdata(down_wdata),
        .uart_rdata(uart_rdata), .uart_ready(uart_ready),
        .uart_err(uart_err), .dma_rdata(dma_rdata),
        .dma_ready(dma_ready), .dma_err(dma_err)
    );

    task automatic check;
        input condition;
        input [255:0] label;
        begin
            #1;
            if (condition !== 1'b1) $fatal(1,"[FAIL] router %0s",label);
            checks = checks + 1;
        end
    endtask

    initial begin
        #1;
        check(!uart_sel && !dma_sel, "idle select");
        psel=1; penable=0; pwrite=0; paddr=32'h40000008;
        #1;
        check(uart_sel && !dma_sel && down_addr==8'h08, "valid UART decode");
        check(prdata===uart_rdata && pready===1'b1, "UART read data");
        penable=1; pwrite=1; pstrb=4'hf; pwdata=32'h000000a5;
        #1;
        check(uart_sel && !dma_sel && down_wdata===32'h000000a5 && !pslverr, "full-word UART write");
        pstrb=4'b0001;
        #1;
        check(!uart_sel && !dma_sel && pslverr && pready, "partial write rejected");
        pstrb=4'b0000;
        #1;
        check(!uart_sel && !dma_sel && pslverr, "zero strobe rejected by PROJECT rule");
        pstrb=0; pwrite=0;
        #1;
        check(uart_sel && !pslverr, "WSTRB ignored on reads");
        paddr=32'h50000008;
        #1;
        check(!uart_sel && !dma_sel && pready && pslverr, "no alias from high address bits");
        paddr=32'h40000005;
        #1;
        check(!uart_sel && !dma_sel && pslverr, "misaligned address rejected");
        paddr=32'h40001004; pwrite=0;
        #1;
        check(!uart_sel && dma_sel && down_addr==8'h04 && prdata===dma_rdata, "DMA register selection");
        dma_ready=0;
        #1;
        check(!pready && !pslverr, "DMA wait propagation");
        dma_ready=1; dma_err=1;
        #1;
        check(pready && pslverr, "DMA error propagation");
        $display("[PASS] router %0d checks",checks);
        $finish;
    end
endmodule
`default_nettype wire
