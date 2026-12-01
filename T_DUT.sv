`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.09.2026 08:45:27
// Design Name: 
// Module Name: T_DUT
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module ahb_apb_bridge_tb;

    
    // AHB Signals
//////////////////////////////////////////////////////////////////////////////////
    //inputs
    logic HCLK,HRESETn,HWRITE,HSEL,HREADY_IN;
    logic [31:0] HADDR, HWDATA;
    logic [1:0]  HTRANS;
    logic [2:0]  HSIZE,HBURST;
    //outputs
    logic        HREADY_OUT,HRESP;
    logic [31:0] HRDATA;
    
    // APB Signals
//////////////////////////////////////////////////////////////////////////////////
    //inputs
    logic [31:0] PADDR,PWDATA;
    logic        PSEL,PENABLE,PWRITE;
    //outputs
    logic [31:0] PRDATA;
    logic        PREADY,PSLVERR;

    //DUT
//////////////////////////////////////////////////////////////////////////////////
    ahb_apb_bridge dut (
        //AHB Input
        .HCLK       (HCLK),
        .HRESETn    (HRESETn),
        .HWRITE     (HWRITE),
        .HSEL       (HSEL),
        .HREADY_IN  (HREADY_IN),
        .HADDR      (HADDR),
        .HWDATA     (HWDATA),
        .HTRANS     (HTRANS),
        .HSIZE      (HSIZE),
        .HBURST     (HBURST),
        // AHB Output
        .HREADY_OUT (HREADY_OUT),
        .HRESP      (HRESP),
        .HRDATA     (HRDATA),
        //APH Input
        .PADDR      (PADDR),
        .PWDATA     (PWDATA),
        .PSEL       (PSEL),
        .PENABLE    (PENABLE),
        .PWRITE     (PWRITE),
        //APH Output
        .PRDATA     (PRDATA),
        .PREADY     (PREADY),
        .PSLVERR    (PSLVERR)
    );


    // Clock
//////////////////////////////////////////////////////////////////////////////////
    initial begin
        HCLK = 0;
        forever #1 HCLK = ~HCLK;
    end


    
    //Sample Test
//////////////////////////////////////////////////////////////////////////////////

    initial begin
    
        // Initial Values
        HRESETn   = 0;

        {HWRITE,HSEL} = 0;
        HREADY_IN = 1;
        HADDR     = 32'b0;
        HWDATA    = 32'b0;
        HTRANS    = 2'b00;
        HSIZE     = 3'b010;
        HBURST    = 3'b000;

        PRDATA    = 32'b0;
        PREADY    = 1;
        PSLVERR   = 0;


        // Reset
        //
        repeat (3) @(posedge HCLK);
        HRESETn = 1;

        @(posedge HCLK);


        // TEST 1: Single Write
        //
        HSEL   = 1;
        HTRANS = 2'b10;              // NONSEQ
        HWRITE = 1;

        HADDR  = 32'h0000_1000;
        HWDATA = 32'hDEAD_BEEF;

        // Hold request for one clock
        @(posedge HCLK);

        HSEL   = 0;
        HTRANS = 2'b00;

        // Timing Assistance
        repeat (3) @(posedge HCLK);


        // TEST 2: Single Read
        //
        PRDATA = 32'hCAFE_BEEF;

        HSEL   = 1;
        HTRANS = 2'b10;              // NONSEQ
        HWRITE = 0;

        HADDR  = 32'h0000_2000;
        HWDATA = 32'b0;

        @(posedge HCLK);

        HSEL   = 0;
        HTRANS = 2'b00;

        repeat (3) @(posedge HCLK);


        $finish;

    end

endmodule
