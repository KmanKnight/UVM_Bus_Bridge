`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Steven Main
// 
// Create Date: 10/19/2026 10:09:02 AM
// Class Name: coverage
// Target Devices: ahb_monitor.sv, apb_monitor.sv, bridge_reg_block.sv
// Description: This class takes transactions from the ahb_monitor and apb_monitor and 
//      tracks them using a single coverage group, and several coverpoints and crosspoints,
//      all through the use of transaction-level modeling (TLM) and analysis fifos. It also
//      combines them with the register interface for additional coverage.
// 
// Dependencies: ahb_monitor.sv, apb_monitor.sv, reg_if.sv, bridge_env.sv
// 
// Revision: 1.1 - Added coverpoints from ahb, apb, and the reg_if 
// Revison 1.0 - Model created and ahb and apb signals added
// 
// Additional Comments: To access most recent coverage report, run the simulation first. 
//      After that:
//      - run write_xsim_coverage
//      - export_xsim_coverage -output_dir ./coverage_report -open_html true
// 
//////////////////////////////////////////////////////////////////////////////////
import uvm_pkg::*;

class bridge_coverage extends uvm_component;
`uvm_component_utils(bridge_coverage)

uvm_tlm_analysis_fifo #(ahb_seq_item) ahb_fifo;
uvm_tlm_analysis_fifo #(apb_seq_item) apb_fifo;

ahb_seq_item ahb_tr;
apb_seq_item apb_tr;
virtual bridge_reg_if reg_vif;

function new(string name, uvm_component parent);
	
		super.new(name, parent);
				
		ahb_fifo = new("ahb_fifo", this);
		apb_fifo = new("apb_fifo", this);
		
		bridge_cg = new();
		
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual bridge_reg_if)::get(
        this, "", "reg_vif", reg_vif
    ))
        `uvm_fatal("REG_IF", "Register interface not found")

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

//CTRL bins
ctrl_en: coverpoint reg_vif.CTRL[0];
ctrl_soft_rst: coverpoint reg_vif.CTRL[1];
ctrl_reserved_mid: coverpoint reg_vif.CTRL[2];
ctrl_err_int_en: coverpoint reg_vif.CTRL[3];
//ctrl_timeout_val: coverpoint reg_vif.CTRL[6:4];
ctrl_timeout_en: coverpoint reg_vif.CTRL[7];
//ctrl_reserved_high: coverpoint reg_vif.CTRL[31:8];

// STATUS bins
status_ready: coverpoint reg_vif.STATUS[0];
status_busy: coverpoint reg_vif.STATUS[1];
status_reserved_2: coverpoint reg_vif.STATUS[3:2];
status_addr_err: coverpoint reg_vif.STATUS[4];
status_pslverr: coverpoint reg_vif.STATUS[5];
status_timeout_err: coverpoint reg_vif.STATUS[6];
status_err_int: coverpoint reg_vif.STATUS[7];
//status_reserved_high: coverpoint reg_vif.STATUS[31:8];

// ERROR_ADDR bins
//error_addr: coverpoint reg_vif.ERROR_ADDR;

// ERROR_INFO bins
error_info_class: coverpoint reg_vif.ERROR_INFO[1:0];
error_info_dir: coverpoint reg_vif.ERROR_INFO[2];
error_info_reserved3: coverpoint reg_vif.ERROR_INFO[3];
error_info_beat: coverpoint reg_vif.ERROR_INFO[7:4];
//error_info_reserved_high: coverpoint reg_vif.ERROR_INFO[31:8];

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
