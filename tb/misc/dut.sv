`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/30/2026 04:10:46 PM
// Design Name: 
// Module Name: dut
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


module dut(
    HCLK, HRESETn, HWRITE, HSEL, HREADY_IN, 
    HTRANS, HSIZE, HBURST, HADDR, 
    HWDATA, HREADY_OUT, HRESP, HRDATA);

//INPUTS
	input logic 		 HRESETn, HWRITE, HSEL, HREADY_IN, HCLK;
	input logic [1:0]  HTRANS;
	input logic [2:0]  HSIZE, HBURST;
	input logic [31:0] HADDR, HWDATA;
	//OUTPUTS
	output logic		 HREADY_OUT, HRESP;
	output logic [31:0] HRDATA;
	
	int clk_cnt;
	
	always_ff @ (negedge HCLK) begin
	   if (HTRANS) begin
	       clk_cnt = 4;
	       HREADY_OUT = 0;
	       HRESP = ~HRESP;
	       HRDATA = ~HWDATA;
	   end
	   if (!clk_cnt) HREADY_OUT = 1;
	   else clk_cnt--;
	end
	

endmodule
