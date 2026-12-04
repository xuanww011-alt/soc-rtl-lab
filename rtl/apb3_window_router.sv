// Learning skeleton: deliberately unfinished. Implements APB4-like downstream
// to two restricted APB3-style peripherals. Complete TODOs on Day 5.
// Verilog-2001 compatible subset; 32-bit addr/data, 4-bit strobe.
`timescale 1ns/1ps
`default_nettype none
module apb3_window_router (
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [31:0] paddr,
    input  wire [31:0] pwdata,
    input  wire [3:0]  pstrb,
    output wire [31:0] prdata,
    output wire        pready,
    output wire        pslverr,
    output wire        uart_sel,
    output wire        dma_sel,
    output wire        down_penable,
    output wire        down_pwrite,
    output wire [7:0]  down_addr,
    output wire [31:0] down_wdata,
    input  wire [31:0] uart_rdata,
    input  wire        uart_ready,
    input  wire        uart_err,
    input  wire [31:0] dma_rdata,
    input  wire        dma_ready,
    input  wire        dma_err
);
    localparam [31:0] UART_BASE = 32'h4000_0000;
    localparam [31:0] DMA_BASE  = 32'h4000_1000;

    // TODO 1: Determine full-width address window and 32-bit alignment.
    wire uart_window = 1'b0;
    wire dma_window  = 1'b0;
    wire aligned     = 1'b0;

    // TODO 2: For a write, allow only pstrb==4'b1111.
    // Read requests must not depend on pstrb.
    wire strobe_ok   = 1'b0;

    // TODO 3: Do not select any target for invalid address/strobe.
    // Keep down_penable and down_pwrite coherent with upstream APB signals.
    assign uart_sel = 1'b0;
    assign dma_sel  = 1'b0;
    assign down_penable = penable;
    assign down_pwrite  = pwrite;
    assign down_addr = paddr[7:0];
    assign down_wdata = pwdata;

    // TODO 4: Multiplex PRDATA/PREADY/PSLVERR by selected target;
    // invalid transaction responds PREADY=1 and PSLVERR=1 during ACCESS;
    // the selected downstream slave may independently return an error.
    assign prdata = 32'h00000000;
    assign pready = 1'b1;
    assign pslverr = 1'b0;

    wire unused_dummy = &{1'b0, uart_window, dma_window, aligned,
                          strobe_ok, uart_rdata, uart_ready, uart_err,
                          dma_rdata, dma_ready, dma_err};
endmodule
`default_nettype wire
