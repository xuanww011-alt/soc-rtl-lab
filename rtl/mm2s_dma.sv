// Learning skeleton. NOT a functional DMA yet: complete on Day 9-11.
// One clock domain, 32-bit aligned AXI4 read-only MM2S, one burst outstanding.
// The command is accepted on cfg_start && !busy. cfg_len_beats must be >=1.
// tlast is asserted on the final accepted beat of the WHOLE descriptor.
`timescale 1ns/1ps
`default_nettype none
module mm2s_dma (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        cfg_start,
    input  wire [31:0] cfg_src_addr,
    input  wire [31:0] cfg_len_beats,
    output wire        busy,
    output wire        done,
    output wire        error,
    output wire [31:0] m_axi_araddr,
    output wire [7:0]  m_axi_arlen,
    output wire [2:0]  m_axi_arsize,
    output wire [1:0]  m_axi_arburst,
    output wire        m_axi_arvalid,
    input  wire        m_axi_arready,
    input  wire [31:0] m_axi_rdata,
    input  wire [1:0]  m_axi_rresp,
    input  wire        m_axi_rlast,
    input  wire        m_axi_rvalid,
    output wire        m_axi_rready,
    output wire [31:0] m_axis_tdata,
    output wire [3:0]  m_axis_tkeep,
    output wire        m_axis_tlast,
    output wire        m_axis_tvalid,
    input  wire        m_axis_tready
);
    // TODO: IDLE -> SEND_AR -> RECEIVE_R -> (SEND_AR or DRAIN) -> DONE
    // 1. AR beat count must obey 16 max and 4KB boundary.
    // 2. R data accepted only when RVALID && RREADY, stored in output buffer.
    // 3. Backpressure must hold TDATA/TLAST while TVALID && !TREADY.
    // 4. Track descriptor's final beat separately from RLAST of each burst.
    // 5. After RRESP error, complete current AXI read burst without discarding
    //    the protocol's remaining beats; define stream suppression/error policy.
    assign busy = 1'b0;
    assign done = 1'b0;
    assign error = 1'b0;
    assign m_axi_araddr = 32'b0;
    assign m_axi_arlen = 8'b0;
    assign m_axi_arsize = 3'd2;
    assign m_axi_arburst = 2'b01;
    assign m_axi_arvalid = 1'b0;
    assign m_axi_rready = 1'b0;
    assign m_axis_tdata = 32'b0;
    assign m_axis_tkeep = 4'hf;
    assign m_axis_tlast = 1'b0;
    assign m_axis_tvalid = 1'b0;
    wire unused_dummy = &{1'b0, clk, rst_n, cfg_start, cfg_src_addr,
                          cfg_len_beats, m_axi_arready, m_axi_rdata,
                          m_axi_rresp, m_axi_rlast, m_axi_rvalid,
                          m_axis_tready};
endmodule
`default_nettype wire
