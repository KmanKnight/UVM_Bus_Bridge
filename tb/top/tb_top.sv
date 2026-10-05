`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/30/2026 02:06:31 PM
// Design Name: 
// Module Name: top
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


module top;
    `include "uvm_macros.svh"
    import uvm_pkg::*;
    import env_pkg::*;
    
    
    bit clk;
    always #5 clk = ~clk;
    
    ahb_if vif (clk);
    
    dut dut (
        .HCLK       (clk),
        .HRESETn    (vif.HRESETn),
        .HWRITE     (vif.HWRITE),
        .HSEL       (vif.HSEL),
        .HREADY_IN  (vif.HREADY_IN),
        .HTRANS     (vif.HTRANS),
        .HSIZE      (vif.HSIZE),
        .HBURST     (vif.HBURST),
        .HADDR      (vif.HADDR),
        .HWDATA     (vif.HWDATA),
        .HREADY_OUT (vif.HREADY_OUT),
        .HRESP      (vif.HRESP),
        .HRDATA     (vif.HRDATA)
    );

    initial begin
        uvm_config_db#(virtual ahb_if)::set(null, "*", "vif", vif);
        run_test("single_write_test");
    end

endmodule
