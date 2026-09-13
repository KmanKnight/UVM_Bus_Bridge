`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Engineer: Steven Main
// 
// Create Date: 09/12/2026 04:45:36 PM
// Module Name: tb_top
// Project Name: Initial UVM Coverage Smoke Test
// Description: Smoke test for initial UVM coverage on Vivado. This is the testbench
//      that will test the coverpoints, crosses, and transition bin of a FIFO.
// 
//////////////////////////////////////////////////////////////////////////////////

module tb_top;

    logic clk;
    
    fifo_if vif(clk);
    
    fifo_coverage cov;
    
    initial clk = 0;
    always #5 clk = ~clk;
        
    sync_fifo dut (
    
        .clk    (clk),
        .rst_n  (vif.rst_n),
        .wr_en  (vif.wr_en),
        .rd_en  (vif.rd_en),
        .wr_data    (vif.wr_data),
        .rd_data    (vif.rd_data),
        .full   (vif.full),
        .empty  (vif.empty)
        
    );
        
    initial begin
        cov = new(vif);
    end
    
    initial begin
    
        vif.rst_n = 0;
        vif.wr_en = 0;
        vif.rd_en = 0;
        vif.wr_data = 0;
        
        #20;
        
        vif.rst_n = 1;
        
        // do a write
        @(negedge clk);
        vif.wr_en = 1;
        vif.wr_data = 8'hA5;
        
        @(negedge clk);
        vif.wr_en = 0;
        
        // do a read
        @(negedge clk);
        vif.rd_en = 1;
        
        @(negedge clk);
        vif.rd_en = 0;
        
        // simultaneous read and write
        @(negedge clk);
        vif.wr_en = 1;
        vif.rd_en = 1;
        vif.wr_data = 8'h3C;
        
        @(negedge clk);
        vif.wr_en = 0;
        vif.rd_en = 0;
        
        // fill the FIFO
        @(negedge clk);
        vif.wr_en = 1;
        
        repeat (8) begin    
            vif.wr_data = vif.wr_data + 1;
            @(negedge clk);
        end

        vif.wr_en = 0;
        
        // empty the FIFO
        @(negedge clk);
        vif.rd_en = 1;
        
        repeat (8) begin
            @(negedge clk);
        end
        
        vif.rd_en = 0;
        
        #20;
        $finish;
        
    end

endmodule
