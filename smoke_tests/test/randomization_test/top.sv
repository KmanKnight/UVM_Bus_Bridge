`timescale 1ns / 1ps


module top;
    import uvm_pkg::*;
    import fifo_pkg::*;
    `include "uvm_macros.svh"
    
    bit clk;
    always #5 clk = ~clk;

    fifo_if vif (clk);
    
    sync_fifo #(
        .DATA_WIDTH(8),
        .DEPTH(8)
     ) dut (
        .clk     (clk),
        .rst_n   (vif.rst_n),
        .wr_en   (vif.wr_en),
        .rd_en   (vif.rd_en),
        .wr_data (vif.wr_data),
        .rd_data (vif.rd_data),
        .full    (vif.full),
        .empty   (vif.empty)
    );
    
    initial begin
        uvm_config_db#(virtual fifo_if)::set(null, "*", "vif", vif);
        run_test("fifo_test");
    end






endmodule
