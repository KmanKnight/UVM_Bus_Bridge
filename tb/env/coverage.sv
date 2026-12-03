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
// Revision: 2.0 - Fixed timing errors, added covergroups for crosses and individual ahb, apb, and register combinations
// Revision 1.2 - Added bins and cross coverage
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
		
		ahb_cg = new();
		apb_cg = new();
		reg_cg = new();
		
		ahb_reg_cross_cg = new();
		apb_reg_cross_cg = new();
//		connectivity_cross_cg = new();
		
endfunction

function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual bridge_reg_if)::get(
        this, "", "reg_vif", reg_vif
    ))
        `uvm_fatal("REG_IF", "Register interface not found")

endfunction


/////////////////////////////////////////////////////////
// AHB Covergroup
/////////////////////////////////////////////////////////

covergroup ahb_cg;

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

// Cross coverage

cross_transfer_size: cross htrans, hsize;

cross_burst_size: cross hburst, hsize;

cross_ahb_response: cross htrans, hresp
{
    illegal_bins idle_error = 
        binsof(htrans.idle) && binsof(hresp.error);
}

endgroup;

//paddr: coverpoint apb_tr.addr;
//{
//    bins valid_addr[] = {apb_tr.addr[1:0] == 0};
//}

///////////////////////////////////////////////////////////////////
//APB Covergroup
///////////////////////////////////////////////////////////////////

covergroup apb_cg();

pwrite: coverpoint apb_tr.write
{
    bins write = {1};
    bins read = {0};
}
//pwdata: coverpoint apb_tr.wdata;
//prdata: coverpoint apb_tr.rdata;
pslverr: coverpoint apb_tr.slverr
{
    illegal_bins error = {1};
    bins no_error = {0};
}
psel: coverpoint apb_tr.sel
{
    bins selected = {1};
    illegal_bins unselected = {0};
}
penable: coverpoint apb_tr.enable
{
    bins enabled = {1};
    illegal_bins disabled = {0};
}

// Cross coverage
cross_apb_psel_penable: cross psel, penable;

endgroup;

/////////////////////////////////////////////////////////
//Register Covergroup
/////////////////////////////////////////////////////////

covergroup reg_cg;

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
    illegal_bins soft_reset_high = {1};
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

// Cross coverage

cross_timeout: cross ctrl_timeout_en, status_timeout_err
{
    illegal_bins err_disabled = 
        binsof(ctrl_timeout_en.timeout_disabled) && binsof(status_timeout_err.timeout_err_set);
}

cross_interrupt: cross ctrl_err_int_en, status_err_int
{
    illegal_bins int_err_disabled = 
        binsof(ctrl_err_int_en.err_int_low) && binsof(status_err_int.err_int_set);
}

cross_busy_ready: cross status_ready, status_busy
{
    illegal_bins both_high = 
        binsof(status_ready.ready) && binsof(status_busy.busy);
    illegal_bins both_low = 
        binsof(status_ready.not_ready) && binsof(status_busy.not_busy);
}

endgroup;

////////////////////////////////////////////////////////////////////////
// Cross Covergroups
////////////////////////////////////////////////////////////////////////

covergroup ahb_reg_cross_cg with function sample(
    bit enable, 
    bit hwrite,
    bit hresp,
    bit addr_err,
    bit reset,
    bit status_ready
);
    
    cp_enable: coverpoint enable;
    cp_hwrite: coverpoint hwrite;
    cp_hresp: coverpoint hresp
    {
        bins error = {1};
        bins no_error = {0};
    }
    cp_addr_err: coverpoint addr_err
    {
        bins error = {1};
        bins no_error = {0};
    }
    cp_reset: coverpoint reset;
    cp_status_ready: coverpoint status_ready;
    
    cross_en_write: cross cp_enable, cp_hwrite;
    cross_addr_err: cross cp_hresp, cp_addr_err{
    illegal_bins illegal_hresp = 
        binsof(cp_hresp.no_error) && binsof(cp_addr_err.error);
    }
    cross_reset_ready: cross cp_reset, cp_status_ready;
    
    

endgroup;

covergroup apb_reg_cross_cg with function sample(
    bit enable,
    bit psel,
    bit pslverr,
    bit reg_pslverr
);

    cp_enable: coverpoint enable
    {
        bins enabled = {1};
        illegal_bins disabled = {0};
    }
    cp_psel: coverpoint psel
    {
        bins selected = {1};
        illegal_bins unselected = {0};
    }
    cp_pslverr: coverpoint pslverr
    {
        illegal_bins error = {1};
        bins no_error = {0};
    }
    cp_reg_pslverr: coverpoint reg_pslverr
    {
        illegal_bins error = {1};
        bins no_error = {0};
    }
    
    cross_en_psel: cross cp_enable, cp_psel;
    cross_pslverr: cross cp_pslverr, cp_reg_pslverr;
//    {
//        illegal_bins illegal_pslverr = 
//            binsof(cp_pslverr.no_error) && binsof(cp_reg_pslverr.error);
//    }

endgroup;

//covergroup connectivity_cross_cg with function sample();

//endgroup;

//cross_ahb_apb_write: cross hwrite, pwrite;

task run_phase(uvm_phase phase);
//    forever begin
//        ahb_fifo.get(ahb_tr);
//        apb_fifo.get(apb_tr);
        
//        bridge_cg.sample();
//    end

    fork

        forever begin
            // AHB coverage
            ahb_fifo.get(ahb_tr);
            ahb_cg.sample();
            
            // Register AHB cross coverage
            ahb_reg_cross_cg.sample(
                reg_vif.CTRL[0],
                ahb_tr.HWRITE,
                ahb_tr.HRESP,
                reg_vif.STATUS[4],
                ahb_tr.HRESETn,
                reg_vif.STATUS[1]
            );
            
        end

        
        forever begin
            // APB coverage
            apb_fifo.get(apb_tr);
            apb_cg.sample();
            
            // Register APB cross coverage
                apb_reg_cross_cg.sample(
                    reg_vif.CTRL[0],
                    apb_tr.sel,
                    apb_tr.slverr,
                    reg_vif.STATUS[5]
                );
            
        end
        
        
        forever begin
            @(negedge reg_vif.clk);
            // Register coverage
            reg_cg.sample();
        end

    join

    
endtask



endclass