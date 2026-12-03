`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/25/2026 04:44:49 PM
// Design Name: 
// Module Name: reg_if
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


interface bridge_reg_if(input logic clk);
    logic [31:0] CTRL;
    logic [31:0] STATUS;
    logic [31:0] ERROR_ADDR;
    logic [31:0] ERROR_INFO;
    
    // added signals
    logic [1:0] fsm_state;
    logic [4:0] cycle_count;
    logic [4:0] beat_count;
    
    
endinterface