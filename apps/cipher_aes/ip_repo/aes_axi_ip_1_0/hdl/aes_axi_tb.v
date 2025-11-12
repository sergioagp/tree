`timescale 1ns / 1ps

module testbench();
    // Parameters
    parameter C_S_AXI_DATA_WIDTH = 32;
    parameter C_S_AXI_ADDR_WIDTH = 8;

    // Signals
    reg S_AXI_ACLK;
    reg S_AXI_ARESETN;
    reg [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR;
    reg S_AXI_AWVALID;
    reg [C_S_AXI_DATA_WIDTH-1:0] S_AXI_WDATA;
    reg [(C_S_AXI_DATA_WIDTH/8)-1:0] S_AXI_WSTRB;
    reg S_AXI_WVALID;
    reg S_AXI_BREADY;
    reg [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR;
    reg S_AXI_ARVALID;
    reg S_AXI_RREADY;
    wire S_AXI_ARREADY;
    wire [C_S_AXI_DATA_WIDTH-1:0] S_AXI_RDATA;
    wire [1:0] S_AXI_RRESP;
    wire S_AXI_RVALID;
    wire S_AXI_WREADY;
    wire [1:0] S_AXI_BRESP;
    wire S_AXI_BVALID;
    wire S_AXI_AWREADY;
    reg [2:0] S_AXI_AWPROT;
    reg [2:0] S_AXI_ARPROT;

    // Clock period constants
    localparam ClockPeriod = 5;
    localparam ClockPeriod2 = 10;

    // Clock and control signals
    integer ClockCount = 10;
    reg sendIt = 0;
    reg readIt = 0;

    // Instantiate the AES AXI IP
    aes_axi_ip_v1_0 #(
        .C_S00_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH),
        .C_S00_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH)
    ) uut (
        .s00_axi_aclk(S_AXI_ACLK),
        .s00_axi_aresetn(S_AXI_ARESETN),
        .s00_axi_awaddr(S_AXI_AWADDR),
        .s00_axi_awprot(S_AXI_AWPROT),
        .s00_axi_awvalid(S_AXI_AWVALID),
        .s00_axi_awready(S_AXI_AWREADY),
        .s00_axi_wdata(S_AXI_WDATA),
        .s00_axi_wstrb(S_AXI_WSTRB),
        .s00_axi_wvalid(S_AXI_WVALID),
        .s00_axi_wready(S_AXI_WREADY),
        .s00_axi_bresp(S_AXI_BRESP),
        .s00_axi_bvalid(S_AXI_BVALID),
        .s00_axi_bready(S_AXI_BREADY),
        .s00_axi_araddr(S_AXI_ARADDR),
        .s00_axi_arprot(S_AXI_ARPROT),
        .s00_axi_arvalid(S_AXI_ARVALID),
        .s00_axi_arready(S_AXI_ARREADY),
        .s00_axi_rdata(S_AXI_RDATA),
        .s00_axi_rresp(S_AXI_RRESP),
        .s00_axi_rvalid(S_AXI_RVALID),
        .s00_axi_rready(S_AXI_RREADY)
    );

    // Clock generation process
    initial begin
        S_AXI_ACLK = 0;
        forever begin
            # (ClockPeriod / 2) S_AXI_ACLK = ~S_AXI_ACLK;
            ClockCount = ClockCount + 1;
        end
    end

    // Write transaction process
    initial begin
        S_AXI_AWVALID = 0;
        S_AXI_WVALID = 0;
        S_AXI_BREADY = 0;
        forever begin
            @(posedge sendIt);
            @(negedge S_AXI_ACLK);
            S_AXI_AWVALID = 1;
            S_AXI_WVALID = 1;
            @(posedge S_AXI_AWREADY && S_AXI_WREADY);
            S_AXI_BREADY = 1;
            @(posedge S_AXI_BVALID);
            if (S_AXI_BRESP != 2'b00) $fatal("AXI data not written");
            S_AXI_AWVALID = 0;
            S_AXI_WVALID = 0;
            S_AXI_BREADY = 0;
        end
    end

    // Read transaction process
    initial begin
        S_AXI_ARVALID = 0;
        S_AXI_RREADY = 0;
        forever begin
            @(posedge readIt);
            @(negedge S_AXI_ACLK);
            S_AXI_ARVALID = 1;
            S_AXI_RREADY = 1;
            @(posedge S_AXI_RVALID && S_AXI_ARREADY);
            if (S_AXI_RRESP != 2'b00) $fatal("AXI data not read");
            S_AXI_ARVALID = 0;
            S_AXI_RREADY = 0;
        end
    end

    // Testbench process
    initial begin
        S_AXI_ARESETN = 0;
        sendIt = 0;
        #(15);
        S_AXI_ARESETN = 1;

        S_AXI_AWADDR = 0;
        S_AXI_WDATA = 32'h00000000;
        S_AXI_WSTRB = 8'b1111;
        sendIt = 1;
        #(1) sendIt = 0;
        @(posedge S_AXI_BVALID);
        @(negedge S_AXI_BVALID);
        S_AXI_WSTRB = 8'b0000;

        S_AXI_AWADDR = 0;
        S_AXI_WDATA = 32'h00000001;
        S_AXI_WSTRB = 8'b1111;
        sendIt = 1;
        #(1) sendIt = 0;
        @(posedge S_AXI_BVALID);
        @(negedge S_AXI_BVALID);
        S_AXI_WSTRB = 8'b0000;

        S_AXI_AWADDR = 0;
        S_AXI_WDATA = 32'h00000002;
        S_AXI_WSTRB = 8'b1111;
        sendIt = 1;
        #(1) sendIt = 0;
        @(posedge S_AXI_BVALID);
        @(negedge S_AXI_BVALID);
        S_AXI_WSTRB = 8'b0000;

        S_AXI_AWADDR = 4;
        S_AXI_WDATA = 32'hA5A5A5A5;
        S_AXI_WSTRB = 8'b1111;
        sendIt = 1;
        #(1) sendIt = 0;
        @(posedge S_AXI_BVALID);
        @(negedge S_AXI_BVALID);
        S_AXI_WSTRB = 8'b0000;

        S_AXI_ARADDR = 0;
        readIt = 1;
        #(1) readIt = 0;
        @(posedge S_AXI_RVALID);
        @(negedge S_AXI_RVALID);
        S_AXI_ARADDR = 4;
        readIt = 1;
        #(1) readIt = 0;
        @(posedge S_AXI_RVALID);
        @(negedge S_AXI_RVALID);

        // Wait forever
        $stop;
    end

endmodule
