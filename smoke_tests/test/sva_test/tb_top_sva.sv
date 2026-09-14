`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Luther Silva
// 
// Create Date: 09/13/2026 11:15:33 PM
// Module Name: tb_top_sva
// Project Name: Initial UVM SVA Smoke Test: 
// Description: Testbench for Initial UVM SVA Smoke Test
// on Vivado. 
//////////////////////////////////////////////////////////////////////////////////


module tb_top_sva;

    logic clk;
    
    fifo_if vif(clk);
    
    initial clk = 0;
    always #5 clk = ~clk;
    
    sync_fifo dut (
        .clk (clk),
        .rst_n (vif.rst_n),
        .wr_en (vif.wr_en),
        .rd_en (vif.rd_en),
        .wr_data (vif.wr_data),
        .rd_data (vif.rd_data),
        .full (vif.full),
        .empty (vif.empty)
    );
    
    sva_smoke checker_inst (
        .clk (clk),
        .rst_n (vif.rst_n),
        .wr_en (vif.wr_en),
        .rd_en (vif.rd_en),
        .empty (vif.empty)
    );
    
    initial begin
        vif.rst_n = 0;
        vif.wr_en = 0;
        vif.rd_en = 0;
        vif.wr_data = 0;
        
        repeat (2) @(negedge clk);
        vif.rst_n = 1;
        
        // do a write
        @(negedge clk);
        vif.wr_en = 1;
        vif.wr_data = 8'hA5;
        
        // disable write
        @(negedge clk);
        vif.wr_en = 0;
        
        repeat (3) @(negedge clk);
        
        $finish;
    end
    
endmodule
