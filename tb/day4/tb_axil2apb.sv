`timescale 1ns/1ps
`default_nettype none
module tb_axil2apb;
localparam integer C_AXI_ADDR_WIDTH = 32;
    localparam integer C_AXI_DATA_WIDTH = 32;

    // 1. Clock and Reset
    logic clk = 1'b0;
    logic S_AXI_ARESETN = 1'b0;

    always #5 clk = ~clk;

    // 2. AXI Write Address
    logic S_AXI_AWVALID;
    wire  S_AXI_AWREADY;
    logic [31:0] S_AXI_AWADDR;
    logic [2:0]  S_AXI_AWPROT;

    // 3. AXI Write Data
    logic S_AXI_WVALID;
    wire  S_AXI_WREADY;
    logic [31:0] S_AXI_WDATA;
    logic [3:0]  S_AXI_WSTRB;

    // 4. AXI Write Response
    wire        S_AXI_BVALID;
    logic       S_AXI_BREADY;
    wire [1:0]  S_AXI_BRESP;

    // 5. AXI Read Address
    logic       S_AXI_ARVALID;
    wire        S_AXI_ARREADY;
    logic [31:0] S_AXI_ARADDR;
    logic [2:0] S_AXI_ARPROT;

    // 6. AXI Read Response
    wire        S_AXI_RVALID;
    logic       S_AXI_RREADY;
    wire [31:0] S_AXI_RDATA;
    wire [1:0]  S_AXI_RRESP;

    // 7. APB Interface
    wire        M_APB_PSEL;
    wire        M_APB_PENABLE;
    logic       M_APB_PREADY;

    wire [31:0] M_APB_PADDR;
    wire        M_APB_PWRITE;
    wire [31:0] M_APB_PWDATA;
    wire [3:0]  M_APB_PWSTRB;
    wire [2:0]  M_APB_PPROT;

    logic [31:0] M_APB_PRDATA;
    logic        M_APB_PSLVERR;

    // 8. DUT
    axil2apb #(
        .C_AXI_ADDR_WIDTH(32),
        .C_AXI_DATA_WIDTH(32),
        .OPT_OUTGOING_SKIDBUFFER(0)
    ) dut (
        .S_AXI_ACLK    (clk),
        .S_AXI_ARESETN (S_AXI_ARESETN),

        .S_AXI_AWVALID (S_AXI_AWVALID),
        .S_AXI_AWREADY (S_AXI_AWREADY),
        .S_AXI_AWADDR  (S_AXI_AWADDR),
        .S_AXI_AWPROT  (S_AXI_AWPROT),

        .S_AXI_WVALID  (S_AXI_WVALID),
        .S_AXI_WREADY  (S_AXI_WREADY),
        .S_AXI_WDATA   (S_AXI_WDATA),
        .S_AXI_WSTRB   (S_AXI_WSTRB),

        .S_AXI_BVALID  (S_AXI_BVALID),
        .S_AXI_BREADY  (S_AXI_BREADY),
        .S_AXI_BRESP   (S_AXI_BRESP),

        .S_AXI_ARVALID (S_AXI_ARVALID),
        .S_AXI_ARREADY (S_AXI_ARREADY),
        .S_AXI_ARADDR  (S_AXI_ARADDR),
        .S_AXI_ARPROT  (S_AXI_ARPROT),

        .S_AXI_RVALID  (S_AXI_RVALID),
        .S_AXI_RREADY  (S_AXI_RREADY),
        .S_AXI_RDATA   (S_AXI_RDATA),
        .S_AXI_RRESP   (S_AXI_RRESP),

        .M_APB_PSEL    (M_APB_PSEL),
        .M_APB_PENABLE (M_APB_PENABLE),
        .M_APB_PREADY  (M_APB_PREADY),
        .M_APB_PADDR   (M_APB_PADDR),
        .M_APB_PWRITE  (M_APB_PWRITE),
        .M_APB_PWDATA  (M_APB_PWDATA),
        .M_APB_PWSTRB  (M_APB_PWSTRB),
        .M_APB_PPROT   (M_APB_PPROT),
        .M_APB_PRDATA  (M_APB_PRDATA),
        .M_APB_PSLVERR (M_APB_PSLVERR)
    );

task automatic send_aw(
    input logic [31:0] addr
);
begin
    @(negedge clk);

    S_AXI_AWADDR  = addr;
    S_AXI_AWPROT  = 3'b000;
    S_AXI_AWVALID = 1'b1;

    // TODO 1:
    @(posedge clk);
    while (S_AXI_AWREADY !== 1'b1) begin
        @(posedge clk);
    end
    // 握手完成，在下降沿撤销 VALID
    @(negedge clk);
    S_AXI_AWVALID = 1'b0;


end
endtask
  


task automatic send_w(
    input logic [31:0] data,
    input logic [3:0]  strb
);
begin
    @(negedge clk);
    S_AXI_WDATA  = data;
    S_AXI_WSTRB  = strb;
    S_AXI_WVALID = 1'b1;

    @(posedge clk);
    while(S_AXI_WREADY !== 1'b1) begin
        @(posedge clk);
    end

    @(negedge clk);
    S_AXI_WVALID = 1'b0;
end
endtask


task automatic send_ar(
    input logic [31:0] addr
);
begin
    @(negedge clk);
    S_AXI_ARADDR  = addr;
    S_AXI_ARPROT  = 3'b000;
    S_AXI_ARVALID = 1'b1;

    @(posedge clk);
    while(S_AXI_ARREADY !== 1'b1) begin
        @(posedge clk);
    end

    @(negedge clk);
    S_AXI_ARVALID = 1'b0;
end
endtask


task automatic recv_b(
    input logic [1:0] expected_resp,
    input integer stall_cycles
);
    logic [1:0] saved_resp;
begin
    @(negedge clk);
    S_AXI_BREADY = 1'b0;

    @(posedge clk);
    while(S_AXI_BVALID !== 1'b1) begin
        @(posedge clk);
    end
    saved_resp = S_AXI_BRESP;

    
    repeat(stall_cycles) begin
        @(posedge clk);
        if(S_AXI_BVALID!==1'b1 || S_AXI_BRESP!==saved_resp) begin
            $fatal(1, "error");
        end
    end

    @(negedge clk);
    S_AXI_BREADY = 1'b1;

    @(posedge clk);
    if (S_AXI_BVALID !== 1'b1)
    $fatal(1, "BVALID dropped before handshake");

    // 检查背压结束时响应是否仍然稳定
    if (S_AXI_BRESP !== saved_resp)
        $fatal(1, "BRESP changed before handshake");

// 检查响应是否符合预期
    if (S_AXI_BRESP !== expected_resp)
        $fatal(1, "BRESP mismatch");

// 结束接收
    @(negedge clk);
    S_AXI_BREADY = 1'b0;
end
endtask


task automatic recv_r(
    input logic [31:0] expected_data,
    input logic [1:0]  expected_resp,
    input integer      stall_cycles
);
    logic [31:0] saved_data;
    logic [1:0]  saved_resp;
begin
    @(negedge clk);
    S_AXI_RREADY = 1'b0;

    @(posedge clk);
    while(S_AXI_RVALID !== 1'b1) begin
        @(posedge clk);
    end
    saved_resp = S_AXI_RRESP;
    saved_data = S_AXI_RDATA;

     repeat(stall_cycles) begin
        @(posedge clk);
        if(S_AXI_RVALID!==1'b1 || S_AXI_RRESP!==saved_resp
            || S_AXI_RDATA!==saved_data) begin
            $fatal(1, "error");
        end
    end

    @(negedge clk);
    S_AXI_RREADY = 1'b1;

    @(posedge clk);
    if (S_AXI_RVALID !== 1'b1)
    $fatal(1, "RVALID dropped before handshake");

    if(S_AXI_RRESP!==saved_resp || S_AXI_RDATA!==saved_data)
    $fatal(1, "RDATA not stable e");

    if(S_AXI_RRESP!==expected_resp || S_AXI_RDATA!==expected_data)
    $fatal(1, "DATA mismatch");
    @(negedge clk);
    S_AXI_RREADY = 1'b0;


end

endtask

integer wait_count = 0;
integer wait_cycles = 3;

// APB 等待计数器
always @(posedge clk) begin
    if (!S_AXI_ARESETN) begin
        wait_count <= 0;
    end
    else if (!M_APB_PSEL || !M_APB_PENABLE) begin
        wait_count <= 0;
    end
    else if (!M_APB_PREADY) begin
        wait_count<=wait_count+1;

    end
    else begin
        wait_count <= 0;
    end
end

// APB PREADY 生成
always @(*) begin
    M_APB_PREADY = 1'b0;
    if (S_AXI_ARESETN &&
        M_APB_PSEL &&
        M_APB_PENABLE &&
        wait_count >= wait_cycles) begin

        M_APB_PREADY = 1'b1;
    end
end

//APB 寄存器读写模型 {{{
logic [31:0] apb_mem [0:3];
integer i, b;

// 1. 寄存器写入
always @(posedge clk) begin
    if (!S_AXI_ARESETN) begin
        for (i = 0; i < 4; i = i + 1)
            apb_mem[i] <= 32'h0000_0000;
    end
    else if (
        M_APB_PSEL &&
        M_APB_PENABLE &&
        M_APB_PREADY &&
        M_APB_PWRITE &&
        addr_valid
    ) begin
        for (b = 0; b < 4; b = b + 1) begin
            if (M_APB_PWSTRB[b]) begin
                apb_mem[M_APB_PADDR[3:2]][b*8+:8] <= M_APB_PWDATA[b*8+:8];
            end
        end
    end
end
// 2. 寄存器读取
always @(*) begin
    M_APB_PRDATA = 32'h0000_0000;

    // TODO 2:
    // 当 PSEL=1 且 PWRITE=0 时，
    // 根据 PADDR[3:2] 返回对应寄存器数据
    if (
        M_APB_PSEL &&
        M_APB_PENABLE &&
        M_APB_PREADY &&
        !M_APB_PWRITE
    )
     M_APB_PRDATA = apb_mem[M_APB_PADDR[3:2]];

end
//}}}}

// APB PSLVERR 错误响应 {{{

logic addr_valid;

// 1. 地址是否合法？
always @(*) begin

   addr_valid = 1'b0;
   if(M_APB_PADDR==32'd0 || M_APB_PADDR==32'd4 || M_APB_PADDR==32'd8 || M_APB_PADDR==32'd12)
    addr_valid = 1'b1;
end

// 2. APB 错误响应
always @(*) begin
    M_APB_PSLVERR = 1'b0;

    // TODO 2：
    // ACCESS 完成且地址非法时
    if(M_APB_PSEL && M_APB_PENABLE && M_APB_PREADY && addr_valid===0)
    M_APB_PSLVERR = 1'b1;

    // 将 PSLVERR 拉高

end
// APB PSLVERR 错误响应结束 }}}

//独立捕获 AXI AW/W 请求{{{
logic aw_seen = 0;
logic w_seen  = 0;

logic [31:0] mon_awaddr;
logic [31:0] mon_wdata;
logic [3:0]  mon_wstrb;
integer apb_write_count = 0;

always @(posedge clk) begin
    if (!S_AXI_ARESETN) begin
        aw_seen <= 1'b0;
        w_seen  <= 1'b0;
        apb_write_count<=0;
    end
    else begin

        if(S_AXI_AWVALID && S_AXI_AWREADY) begin
            aw_seen <= 1'b1;
            mon_awaddr<=S_AXI_AWADDR;
        end
        if(S_AXI_WVALID && S_AXI_WREADY) begin
            w_seen <= 1'b1;
            mon_wdata <= S_AXI_WDATA;
            mon_wstrb <= S_AXI_WSTRB;
        end

        if(M_APB_PSEL && M_APB_PENABLE && M_APB_PREADY && M_APB_PWRITE) begin
            if(aw_seen===1 && w_seen===1) begin
                if(M_APB_PADDR!==mon_awaddr) 
                $fatal(1, "AXI write address mismatch: APB=%0h AXI=%0h", M_APB_PADDR, mon_awaddr);
                if(M_APB_PWDATA!==mon_wdata) 
                $fatal(1, "AXI W data mismatch: APB write data %0h does not match AXI W data %0h", M_APB_PWDATA, mon_wdata);
                if(M_APB_PWSTRB!==mon_wstrb) 
                $fatal(1, "AXI W strobe mismatch: APB write strobe %0h does not match AXI W strobe %0h", M_APB_PWSTRB, mon_wstrb);
                apb_write_count <= apb_write_count + 1;
                aw_seen <= 1'b0;
                w_seen<=   1'b0;
            end
            else begin
                $fatal(1, "APB write count mismatch: AXI AW/W not seen but APB write ");
            end
        end

    end
end
  
///}}}独立捕获 AXI AW/W 请求


///读事务与 B/R 响应 Scoreboard{{{
logic ar_seen = 0;
logic r_pending = 0;
logic b_pending = 0;

logic [31:0] mon_araddr;
logic [31:0] expected_rdata;
logic [1:0]  expected_rresp;
logic [1:0]  expected_bresp;

integer apb_read_count = 0;
integer axi_r_count = 0;
integer axi_b_count = 0;
always @(posedge clk) begin
    if (!S_AXI_ARESETN) begin
        ar_seen <= 1'b0;
        r_pending <= 1'b0;
        b_pending <= 1'b0;

        apb_read_count <= 0;
        axi_r_count <= 0;
        axi_b_count <= 0;
    end
    else begin

        // TODO 1：AXI AR 握手
        // 保存 ARADDR，置位 ar_seen
        if(S_AXI_ARVALID && S_AXI_ARREADY) begin
            mon_araddr<=S_AXI_ARADDR;
            ar_seen<=1'b1; // AXI AR 握手
        end
        // TODO 2：APB 读完成
        // 检查 ar_seen、PADDR
        // 保存 PRDATA、PSLVERR
        // 置位 r_pending，清除 ar_seen
        // apb_read_count 加1
        if(M_APB_PSEL && M_APB_PENABLE && !M_APB_PWRITE && M_APB_PREADY) begin
            if(ar_seen!==1) $fatal(1,"APB read count mismatch: AXI AR not seen but APB read");
            if(M_APB_PADDR!==mon_araddr) $fatal(1,"APB read mismatch: AXI ARADDR mismatch");
            expected_rdata<=M_APB_PRDATA;
            expected_rresp<={M_APB_PSLVERR,1'b0};
            r_pending<=1'b1;
            ar_seen<=1'b0;
            apb_read_count<=apb_read_count+1;
        end
        // TODO 3：APB 写完成
        // 保存 PSLVERR 对应的 BRESP
        // 置位 b_pending
        if(M_APB_PSEL && M_APB_PENABLE && M_APB_PWRITE && M_APB_PREADY) begin
            expected_bresp<={M_APB_PSLVERR,1'b0};
            b_pending<=1'b1;
        end


        // TODO 4：AXI R 握手
        // 检查 r_pending
        // 比较 RDATA、RRESP
        // 清除 r_pending，axi_r_count 加1
        if(S_AXI_RVALID && S_AXI_RREADY) begin
            if(r_pending!==1'b1) $fatal(1, "APB R not send but AXI R received");
            if(S_AXI_RDATA!==expected_rdata) $fatal(1,"APB RDATA mismatch: AXI RDATA mismatch");
            if(S_AXI_RRESP!==expected_rresp) $fatal(1,"APB RRESP mismatch: AXI RRESP mismatch");
            r_pending<=1'b0;
            axi_r_count<=axi_r_count+1;
        end
        // TODO 5：AXI B 握手
        // 检查 b_pending
        // 比较 BRESP
        // 清除 b_pending，axi_b_count 加1

        if(S_AXI_BVALID && S_AXI_BREADY) begin
            if(b_pending!==1'b1) $fatal(1, "APB B not send but AXI B received");
            if(S_AXI_BRESP!==expected_bresp) $fatal(1,"APB BRESP mismatch: AXI BRESP mismatch");
            b_pending<=1'b0;
            axi_b_count<=axi_b_count+1;
        end

    end
end
///}}}读事务与 B/R 响应 Scoreboard

initial begin

    //初始化
    S_AXI_AWVALID=1'b0;
    S_AXI_AWADDR=32'h00000000;
    S_AXI_AWPROT=3'b000;

    S_AXI_WDATA=32'h00000000;
    S_AXI_WVALID=1'b0;
    S_AXI_WSTRB=4'b0000;
    
    S_AXI_ARADDR=32'h00000000;
    S_AXI_ARPROT=3'b000;
    S_AXI_ARVALID=1'b0;

    S_AXI_RREADY=1'b0;
    S_AXI_BREADY=1'b0;

    M_APB_PSLVERR=1'b0;
    M_APB_PREADY=1'b0;
    M_APB_PRDATA=32'h00000000;

    S_AXI_ARESETN=1'b0;

    $dumpfile("build/tb_axil2apb.vcd");
    $dumpvars(0,tb_axil2apb);

    repeat(4) @(negedge clk);
    S_AXI_ARESETN=1'b1;
    repeat(2) @(negedge clk);
    if(S_AXI_AWREADY!==1)  $fatal(1, "AXI AW not ready");
    if(S_AXI_WREADY!==1) $fatal(1, "AXI W not ready");
    if(S_AXI_ARREADY!==1)  $fatal(1,"AXI AR not ready");
    if(S_AXI_BVALID!==0) $fatal(1, "AXI B not valid");
    if(S_AXI_RVALID!==0) $fatal(1, "AXI R not valid");

    if(M_APB_PSEL!==0 || M_APB_PENABLE!==0)
    $fatal(1, "APB PSEL/PENABLE not 0");
     $display("[PASS] E-01 reset smoke test");


    //：AW 先到、W 后到的定向测试{{{
    @(negedge clk)
    send_aw(32'h00000004);

    repeat(2) begin
        @(posedge clk);
        if(aw_seen!==1'b1) $fatal(1, "failed:AW not seen");
        if(w_seen!==1'b0) $fatal(1, "failed:W seen");
        if(mon_awaddr!==32'h00000004) $fatal(1, "failed:AWADDR mismatch");
        if(M_APB_PSEL!==1'b0 || M_APB_PENABLE!==1'b0) $fatal(1, "failed:APB time error");
    end

    // E2：发送写数据
    // TODO 1：调用 send_w()
    // data = 32'h12345678
    // strb = 4'b1111
    // AW/W 配对后应该进入 APB SETUP
    @(negedge clk);
    send_w(32'h12345678,4'b1111);
    if (M_APB_PSEL !== 1'b1 ||
    M_APB_PENABLE !== 1'b0 ||
    M_APB_PWRITE !== 1'b1 ||
    M_APB_PADDR !== 32'h0000_0004)
    $fatal(1, "E-02: APB SETUP mismatch");

    // E3：接收写响应
    // TODO 2：调用 recv_b()
    // expected_resp = 2'b00
    // stall_cycles = 2

    recv_b(2'b00, 2);


    // E4：检查事务完成
    // TODO 3：检查 apb_mem[1] 的值
    // 应该等于 32'h12345678
    if(apb_mem[1]!==32'h12345678) $fatal(1, "E-04: APB MEM mismatch");
    

    // TODO 4：检查下面两个计数器
    // apb_write_count == 1
    // axi_b_count == 1
    if(apb_write_count!==1 || axi_b_count!==1) $fatal(1, "E-04: APB MEM mismatch");
    $display("[PASS] E-02 test");


    
    $display("[RUN] E-03 W before AW");
    // 1. W 先到
    send_w(32'hCAFE_BABE, 4'b1111);
    // 2. AW 尚未到达，Bridge 不应启动 APB
    repeat (2) begin
        @(negedge clk);
        if(M_APB_PSEL!==1'b0 || M_APB_PENABLE!==1'b0)
        $fatal(1, "M_APB should not start APB before AW");
    end

    // 3. AW 后到
    send_aw(32'h0000_0008);

    // TODO 2：检查 APB SETUP 的
    // PSEL、PENABLE、PWRITE、PADDR
    if(M_APB_PSEL!==1'b1 || M_APB_PENABLE!==1'b0 || M_APB_PWRITE!==1'b1 || 
    M_APB_PADDR!==32'h0000_0008 || M_APB_PWDATA!==32'hCAFE_BABE) 
    $fatal(1, "E-03: APB SETUP mismatch");

    // 4. 等待 B 响应
    recv_b(2'b00,2);

    // 5. 最终检查
    // TODO 4：apb_mem[2] == 32'hCAFE_BABE
    // TODO 5：累计 apb_write_count == 2
    //         累计 axi_b_count == 2
    if(apb_mem[2]!==32'hCAFE_BABE) $fatal(1, "E-03: APB MEM mismatch");
    if(apb_write_count!==2) $fatal(1, "E-03: APB write count mismatch");
    if(axi_b_count!==2) $fatal(1, "E-03: XXIL read B count mismatch");

    $display("[PASS] E-03 W before AW");


    $display("[RUN] E-04 AW/W simultaneous");

    // TODO 1：使用 fork...join 并行调用
    // send_aw(32'h0000_000C)
    // send_w(32'hDEAD_BEEF, 4'b1111)
    fork
        send_aw(32'h0000_000C);
        send_w(32'hDEAD_BEEF,4'b1111);
    join

    // TODO 2：检查 APB SETUP
    // PSEL=1, PENABLE=0, PWRITE=1
    // PADDR=0x000C
    // PWDATA=0xDEADBEEF
    if(M_APB_PSEL!==1'b1 || M_APB_PENABLE!==1'b0 || M_APB_PWRITE!==1'b1 || 
    M_APB_PADDR!==32'h0000_000C || M_APB_PWDATA!==32'hDEAD_BEEF) 
    $fatal(1, "E-04: APB SETUP mismatch");

    // TODO 3：调用 recv_b()
    // OKAY 响应，2拍背压
    recv_b(2'b00,2);

    // TODO 4：检查 apb_mem[3]
    if(apb_mem[3]!==32'hDEAD_BEEF) $fatal(1, "E-04 APB MEM mismatch");
    
    // TODO 5：检查累计计数
    // apb_write_count == 3
    // axi_b_count == 3
    if(apb_write_count!==3) $fatal(1, "E-04: APB write count mismatch");
    if(axi_b_count!==3) $fatal(1, "E-04: XXIL read B count mismatch");
    $display("[PASS] E-04 AW/W simultaneous");



    $display("[RUN] E-05 APB wait cycles");

    // 1. 配置等待周期
    wait_cycles = 5;
    // 2. AW/W 同时发送
    fork
        send_aw(32'h0000_0000);
        send_w(32'h55AA_33CC, 4'b1111);
    join

    // 3. send_aw/send_w 返回后，检查SETUP
    if (M_APB_PSEL !== 1'b1 ||
        M_APB_PENABLE !== 1'b0)
        $fatal(1, "E-05: SETUP failed");

    // 4. 下一个上升沿采样SETUP
    // 该上升沿之后才进入ACCESS
    @(posedge clk);

    if (M_APB_PSEL !== 1'b1 ||
        M_APB_PENABLE !== 1'b0)
        $fatal(1, "E-05: SETUP cycle missing");

    // 5. 检查连续5个ACCESS等待沿
    repeat (5) begin
        @(posedge clk);
        if(M_APB_PSEL!==1 || M_APB_PENABLE!==1 || M_APB_PREADY!==0)
        $fatal(1, "E-05:not at least 5  ACCESS  ");
        if(M_APB_PADDR!==32'h0000_0000 || M_APB_PWRITE!==1 || M_APB_PWDATA!==32'h55AA_33CC || M_APB_PWSTRB!=4'b1111)
        $fatal(1, "E-05: ACCESS failed,data not stable");
        // TODO 1：
        // 检查PSEL=1、PENABLE=1、PREADY=0
        // 检查PADDR、PWRITE、PWDATA、PWSTRB稳定
    end

    // 6. 第6个ACCESS上升沿应完成事务
    // TODO 2：
    // 检查PSEL=1、PENABLE=1、PREADY=1
    @(posedge clk);
    if(M_APB_PSEL!==1 || M_APB_PENABLE!==1 || M_APB_PREADY!==1)
    $fatal(1, "E-05: ACCESS cycle not end");
    
    // 7. 等待NBA完成，检查寄存器更新
    #1
    if(apb_mem[0]!==32'h55AA_33CC) $fatal(1, "APB data write failed");
    

    // 8. 接收AXI写响应
    recv_b(2'b00, 2);
    // TODO 4：检查累计事务计数均为4
    if(apb_write_count!==4) $fatal(1, "E-05: APB write count mismatch");
    if(axi_b_count!==4) $fatal(1, "E-05: AXIL read B count mismatch");
    $display("[PASS] E-05 APB wait cycles");
  
  
    
    $display("[RUN] E-06 BREADY backpressure");

    // 1. 不插入 APB 等待周期
    wait_cycles = 0;

    // 2. 并行发送 AW/W
    fork
        send_aw(32'h0000_0004);
        send_w(32'hA1B2_C3D4, 4'b1111);
    join

    // TODO 1：检查 APB SETUP
    // PSEL=1, PENABLE=0
    // PWRITE=1, PADDR=0x0004
    if (M_APB_PSEL !== 1'b1 || M_APB_PENABLE !== 1'b0)
        $fatal(1, "E-05: SETUP cycle missing");
    if(M_APB_PWRITE!==1 || M_APB_PADDR!==32'h0004)
    $fatal(1, "write address/direction mismatch");

    // TODO 2：调用 recv_b()
    // 预期 OKAY 响应
    // BREADY 背压5拍
    recv_b(2'b00,5);

    // TODO 3：检查 apb_mem[1]
    // 应为 32'hA1B2_C3D4
    if(apb_mem[1]!==32'hA1B2_C3D4) $fatal(1, "write data mismatch");

    // TODO 4：检查累计事务数量
    // apb_write_count == 5
    // axi_b_count == 5
    if(apb_write_count!==5) $fatal(1, "E-06: APB write count mismatch");
    if(axi_b_count!==5) $fatal(1, "E-06: AXIL read B count mismatch");

    // TODO 5：recv_b 返回后，确认 BVALID 已清零
    if(S_AXI_BVALID !== 1'b0) $fatal(1, "BVALID not cleared after recv_b()");
    $display("[PASS] E-06 BREADY backpressure");
  
    

    
    $display("[RUN] E-07 RREADY backpressure");

    // 1. 配置 APB 等待周期
    wait_cycles = 3;

    // 2. 发送 AXI 读地址
    send_ar(32'h0000_0004);

    // TODO 1：检查 APB SETUP
    // PSEL=1
    // PENABLE=0
    // PWRITE=0
    // PADDR=0x0004
    if (M_APB_PSEL !== 1'b1 || M_APB_PENABLE !== 1'b0)
        $fatal(1, "E-07: SETUP cycle missing");
    if(M_APB_PWRITE!==0 || M_APB_PADDR!==32'h0004)
    $fatal(1, " read address/direction mismatch");


    // TODO 2：接收 AXI R 响应
    // 使用 recv_r()
    // expected_data = 32'hA1B2_C3D4
    // expected_resp = 2'b00
    // stall_cycles = 5
    recv_r(32'hA1B2_C3D4, 2'b00, 5);

    // TODO 3：检查读事务数量
    // apb_read_count == 1
    // axi_r_count == 1
    if(apb_read_count!==1) $fatal(1, "E-07 APB read count mismatch");
    if(axi_r_count!==1) $fatal(1, "E-07 AXIL read R count");


    // TODO 4：检查 RVALID 已撤销
    if(S_AXI_RVALID!==0) $fatal(1, "RVALID not cleared after recv_r()");
    $display("[PASS] E-07 RREADY backpressure");

    //
    $display("[RUN] E-08 PSLVERR test");
    // 1. 设置 APB 等待周期
    wait_cycles = 1;

    // 2. 向非法地址发送写事务
    fork
        send_aw(32'h0000_0010);
        send_w(32'hDEAD_BEEF, 4'b1111);
    join

    // TODO 1：检查 APB SETUP
    // PSEL=1、PENABLE=0、PWRITE=1
    // PADDR=0x0010
    if(M_APB_PSEL !== 1'b1 || M_APB_PENABLE !== 0 || M_APB_PWRITE !== 1)
    $fatal(1, "E-08 APB SETUP cycle missing");
    if(M_APB_PADDR!==32'h0010) $fatal(1, "E-08 APB ADDR mismatch");


    // TODO 2：调用 recv_b()
    // expected_resp = 2'b10
    // stall_cycles = 2
    recv_b(2'b10, 2);


    // TODO 3：检查非法写入没有修改 apb_mem[0]
    // E-05 已将它写成 32'h55AA_33CC
    // 注意：0x0010 的 PADDR[3:2] 也是 00
    // 所以该检查能发现错误的地址回绕
    if(apb_mem[0]!=32'h55AA_33CC) $fatal(1, "E-08 APB write failed");


    // TODO 4：检查累计事务数量
    // apb_write_count == 6
    // axi_b_count == 6
    if(apb_write_count!==6 || axi_b_count!==6) $fatal(1, "E-08 APB write count mismatch");


    $display("[PASS] E-08 PSLVERR test");

    //
    //
    $display("[RUN] E-09 Read/Write arbitration");

    // 1. 配置 APB 等待周期
    wait_cycles = 3;

    // 2. 同时发起 AW、W、AR
    fork
        // TODO 1：
        send_aw(32'h0008);
        send_w(32'h0BADC0DE, 4'b1111);
        send_ar(32'h0000_0004);
    join

    // 3. 接收 AXI B/R 响应
    // 两个响应接收任务可以并行运行
    fork
        // TODO 2：
        recv_b(2'b00,2);
        recv_r(32'hA1B2C3D4,2'b00,2);
    join

    // 4. 检查写入结果
    // TODO 4：检查 apb_mem[2] == 32'h0BAD_C0DE
    if(apb_mem[2]!=32'h0BAD_C0DE) $fatal(1, "E-09 APB write failed");

    // 5. 检查累计事务数量
    // TODO 5：
    // apb_write_count == 7
    // axi_b_count == 7
    // apb_read_count == 2
    // axi_r_count == 2
    if(apb_write_count!=7 || axi_b_count!=7 || apb_read_count!=2 || axi_r_count!=2)
    $fatal(1, "E-09 APB write failed");


    // 6. 检查没有未完成的响应
    // TODO 6：
    // b_pending == 0
    // r_pending == 0
    // BVALID == 0
    // RVALID == 0
    if(b_pending!==0 || r_pending!==0 ||S_AXI_BVALID!==0 ||S_AXI_RVALID!==0)
    $fatal(1, "E-09 有没有未完成的响应");


    $display("[PASS] E-09 Read/Write arbitration");
    $finish;

    
end

initial begin
    #100000;
    $fatal(1, "timeout");
end
  

endmodule
  
  
  