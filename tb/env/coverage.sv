`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/19/2026 10:09:02 AM
// Design Name: 
// Module Name: coverage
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
import uvm_pkg::*;

class bridge_coverage extends uvm_component;
`uvm_component_utils(bridge_coverage)

uvm_tlm_analysis_fifo #(ahb_seq_item) ahb_fifo;
uvm_tlm_analysis_fifo #(apb_seq_item) apb_fifo;

ahb_seq_item ahb_tr;
apb_seq_item apb_tr;

function new(string name, uvm_component parent);
	
		super.new(name, parent);
				
		ahb_fifo = new("ahb_fifo", this);
		apb_fifo = new("apb_fifo", this);
		
		bridge_cg = new();
		
endfunction

covergroup bridge_cg;

hwrite: coverpoint ahb_tr.HWRITE;
htrans: coverpoint ahb_tr.HTRANS;
hsize: coverpoint ahb_tr.HSIZE;
hburst: coverpoint ahb_tr.HBURST;
//haddr: coverpoint ahb_tr.HADDR;
//{
//    bins valid_addr[] = {ahb_tr.HADDR[1:0] == 0};
//}
//hwdata: coverpoint ahb_tr.HWDATA;
hresp: coverpoint ahb_tr.HRESP;
//hrdata: coverpoint ahb_tr.HRDATA;
hsel: coverpoint ahb_tr.HSEL;
hready_in: coverpoint ahb_tr.HREADY_IN;
hready_out: coverpoint ahb_tr.HREADY_OUT;

//paddr: coverpoint apb_tr.addr;
//{
//    bins valid_addr[] = {apb_tr.addr[1:0] == 0};
//}

pwrite: coverpoint apb_tr.write;
//pwdata: coverpoint apb_tr.wdata;
//prdata: coverpoint apb_tr.rdata;
pslverr: coverpoint apb_tr.slverr;
psel: coverpoint apb_tr.sel;
penable: coverpoint apb_tr.enable;

//ahb_apb_cross_wdata: cross pwdata, hwdata;
//ahb_apb_cross_rdata: cross prdata, hrdata;

endgroup

task run_phase(uvm_phase phase);
    forever begin
        ahb_fifo.get(ahb_tr);
        apb_fifo.get(apb_tr);
        
        bridge_cg.sample();
    end
endtask

//tr.addr = vif.PADDR;
//		tr.write = vif.PWRITE;
//		tr.wdata = vif.PWDATA;
//		tr.rdata = vif.PRDATA;
//		tr.slverr = vif.PSLVERR;
		
//		// Add these signals to monitor
//		tr.sel    = vif.PSEL;
//        tr.enable = vif.PENABLE;



endclass
