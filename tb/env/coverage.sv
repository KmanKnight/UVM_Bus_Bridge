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
// Revision: 1.2 - Added bins and cross coverage
// Revision 1.1 - Added coverpoints from ahb, apb, and the reg_if 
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

/////////////////////////////////////////////////////////
// AHB Coverpoints
/////////////////////////////////////////////////////////

hresetn: coverpoint ahb_tr.HRESETn
{
    bins reset = {0};
    bins no_reset = {1};
}

hwrite: coverpoint ahb_tr.HWRITE
{
    bins read = {1'b0};
    bins write = {1'b1};
}

htrans: coverpoint ahb_tr.HTRANS
{
    bins idle = {2'b00};
    ignore_bins idle_unused = {2'b01};
    bins nonseq = {2'b10};
    bins seq = {2'b11};
}

hsize: coverpoint ahb_tr.HSIZE
{
    bins word = {3'b010};
    illegal_bins other_size = default;
}
hburst: coverpoint ahb_tr.HBURST
{
    bins incr1 = {3'b0};
    bins incr4 = {3'b11};
    bins incr8 = {3'b101};
    bins incr16 = {3'b111};
    illegal_bins other = default;
}
//haddr: coverpoint ahb_tr.HADDR;
//{
//    bins valid_addr[] = {ahb_tr.HADDR[1:0] == 0};
//}
//hwdata: coverpoint ahb_tr.HWDATA;
hresp: coverpoint ahb_tr.HRESP
{
    bins error = {1};
    bins no_error = {0};
}
//hrdata: coverpoint ahb_tr.HRDATA;
hsel: coverpoint ahb_tr.HSEL
{
    bins selected = {1};
    bins unselected = {0};
}

hready_in: coverpoint ahb_tr.HREADY_IN
{
    bins ready = {1};
    bins not_ready = {0};
}

hready_out: coverpoint ahb_tr.HREADY_OUT
{
    bins ready = {1};
    bins not_ready = {0};
}

//paddr: coverpoint apb_tr.addr;
//{
//    bins valid_addr[] = {apb_tr.addr[1:0] == 0};
//}

///////////////////////////////////////////////////////////////////
//APB Coverpoints
///////////////////////////////////////////////////////////////////

pwrite: coverpoint apb_tr.write
{
    bins write = {1};
    bins read = {0};
}
//pwdata: coverpoint apb_tr.wdata;
//prdata: coverpoint apb_tr.rdata;
pslverr: coverpoint apb_tr.slverr
{
    bins error = {1};
    bins no_error = {0};
}
psel: coverpoint apb_tr.sel
{
    bins selected = {1};
    bins unselected = {0};
}
penable: coverpoint apb_tr.enable
{
    bins enabled = {1};
    bins disabled = {0};
}

/////////////////////////////////////////////////////////
//CTRL Coverpoints
/////////////////////////////////////////////////////////

ctrl_en: coverpoint reg_vif.CTRL[0]
{
    bins bridge_enabled = {1};
    bins bridge_disabled = {0};
}

ctrl_soft_rst: coverpoint reg_vif.CTRL[1]
{
    bins soft_reset_high = {1};
    bins soft_reset_low = {0};
}

ctrl_reserved_mid: coverpoint reg_vif.CTRL[2]
{
    bins zero = {0};
    illegal_bins set = {1};
}

ctrl_err_int_en: coverpoint reg_vif.CTRL[3]
{
    bins err_int_high = {1};
    bins err_int_low = {0};
}

ctrl_timeout_val: coverpoint reg_vif.CTRL[6:4]
{
    bins timeout_values[] = {[0:7]};
}

ctrl_timeout_en: coverpoint reg_vif.CTRL[7]
{
    bins timeout_enabled = {1};
    bins timeout_disabled = {0};
}

ctrl_reserved_high: coverpoint reg_vif.CTRL[31:8]
{
    bins zero = {24'h0};
    illegal_bins set = default;
}

///////////////////////////////////////////////////////////
// STATUS coverpoints
///////////////////////////////////////////////////////////

status_ready: coverpoint reg_vif.STATUS[0]
{
    bins ready = {1};
    bins not_ready = {0};
}

status_busy: coverpoint reg_vif.STATUS[1]
{
    bins busy = {1};
    bins not_busy = {0};
}

status_reserved_2: coverpoint reg_vif.STATUS[3:2]
{
    bins zero = {2'b0};
    illegal_bins set = default;
}

status_addr_err: coverpoint reg_vif.STATUS[4]
{
    bins addr_err_set = {1};
    bins addr_err_unset = {0};
}

status_pslverr: coverpoint reg_vif.STATUS[5]
{
    bins target_err_set = {1};
    bins target_err_unset = {0};
}

status_timeout_err: coverpoint reg_vif.STATUS[6]
{
    bins timeout_err_set = {1};
    bins timeout_err_unset = {0};
}

status_err_int: coverpoint reg_vif.STATUS[7]
{
    bins err_int_set = {1};
    bins err_int_unset = {0};
}
//status_reserved_high: coverpoint reg_vif.STATUS[31:8];

// ERROR_ADDR bins
//error_addr: coverpoint reg_vif.ERROR_ADDR;


/////////////////////////////////////////////////////////////
// ERROR_INFO coverpoints
/////////////////////////////////////////////////////////////

error_info_class: coverpoint reg_vif.ERROR_INFO[1:0]
{
    bins none = {2'b00};
    bins address = {2'b01};
    bins timeout = {2'b10};
    bins target = {2'b11};
}

error_info_dir: coverpoint reg_vif.ERROR_INFO[2]
{
    bins dir_read = {0};
    bins dir_write = {1};
}
error_info_reserved3: coverpoint reg_vif.ERROR_INFO[3]
{
    bins zero = {4'b0};
    illegal_bins set = default;
}
error_info_beat: coverpoint reg_vif.ERROR_INFO[7:4]
{
    bins beat[] = {[0:4]};
}
error_info_reserved_high: coverpoint reg_vif.ERROR_INFO[31:8]
{
    bins zero = {24'b0};
    illegal_bins set = default;
}

////////////////////////////////////////////////////////////////////////
// Cross Coverage
////////////////////////////////////////////////////////////////////////

cross_ahb_apb_write: cross hwrite, pwrite;

cross_transfer_size: cross htrans, hsize;

cross_burst_size: cross hburst, hsize;

cross_ahb_response: cross htrans, hresp;

cross_apb_phase: cross psel, penable;

cross_en_write: cross ctrl_en, hwrite;

cross_en_psel: cross ctrl_en, psel;

cross_timeout: cross ctrl_timeout_en, status_timeout_err;

cross_target_err: cross pslverr, status_pslverr;

cross_addr_err: cross hresp, status_addr_err;

cross_interrupt: cross ctrl_err_int_en, status_err_int;

endgroup

task run_phase(uvm_phase phase);
    forever begin
        ahb_fifo.get(ahb_tr);
        apb_fifo.get(apb_tr);
        
        bridge_cg.sample();
    end
endtask



endclass