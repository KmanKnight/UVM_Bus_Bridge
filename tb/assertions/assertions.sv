`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Steven Main
// 
// Create Date: 10/14/2026 11:01:03 AM
// Module Name: assertions
// Target Devices: ahb_if, apb_if, reg_if
// Description: The assertions module takes signals from the DUT interfaces and checks
//      them directly against a clocked check against the rows of the Executable Test
//      Plan (XTP). The signals bind within the tb_top using interfaces.
// 
// Dependencies: 
// 
// Revision: 1.1 - Added register signals
// Revision 1.0 - Created ahb and apb signal assertions
// Additional Comments: N/A
// 
//////////////////////////////////////////////////////////////////////////////////

// Rows to create checks - 12
// 16,18,23,24,26,30,31,35,36,37,38,40
// Rows completed - 14
// 2, 3, 4, 5, 6, 10, 14, 17, 19, 20, 21, 25, 29 
// Completion - 50%
`include "uvm_macros.svh"
import uvm_pkg::*;

module assertions(
    ahb_if ahb,
    apb_if apb,
    bridge_reg_if ral
    );
    
    
    typedef enum logic [1:0]
    {
        IDLE,
        SETUP,
        ACTIVE
    } state_t;
    
    state_t current_state;
    state_t next_state;
    
    // Predict the FSM behavior for checking
    always_comb begin
        case(current_state)
        IDLE:
        if(ahb.HSEL && ahb.HREADY_IN && (ahb.HTRANS == 2'b01 || ahb.HTRANS == 2'b11) && ral.CTRL[0] == 1'b1)
            next_state = SETUP;
        else
            next_state = IDLE;
        SETUP: next_state = ACTIVE;
        ACTIVE: 
        if(!apb.PREADY)
            next_state = ACTIVE;
        else
            next_state = IDLE;
        endcase
    end
    
    always_ff @(posedge ahb.HCLK) begin
    if(!ahb.HRESETn)
        current_state <= IDLE;
    else
        current_state <= next_state;
    end
 
// Signs of life   
//    initial begin
//        $display("BRIDGE SVA: Assertions module bounded!");
//    end
    
    // XTP - 2
    property data_path; // writes, addresses and data all equal ahb/apb side during a transfer
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
             (ahb.HREADY_OUT && !apb.PSEL && ahb.HADDR < 32'hF00) |=> ((ahb.HADDR == apb.PADDR) && (ahb.HWRITE == apb.PWRITE) && (!(ahb.HWRITE == apb.PWRITE)||(ahb.HWDATA == apb.PWDATA)));
    endproperty
    
    assert_data_path: assert property(data_path)
        else `uvm_error("SVA_DATA_PATH",$sformatf("assert_data_path failed at %0t", $time));
    
    // XTP - 3 
    property write_to_error; // writing to error_info or error_addr has no affect and returns HRESP = 0;
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            ((ahb.HADDR == 32'hF0C || ahb.HADDR == 32'hF08) && ahb.HWRITE) |-> (!ahb.HRESP && $stable(ahb.HWDATA));
    endproperty
    
    assert_write_to_error: assert property(write_to_error)
        else `uvm_error("SVA_WR_TO_ERR",$sformatf("assert_write_to_error failed at %0t", $time));
    
    // XTP - 4 & 5
    property write_to_status; // writing to status clears bits [7:4] and [1:0] individually and ignores the reserved bits 
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            (current_state == IDLE && ahb.HWRITE && ahb.HADDR == 32'hF04) |-> (ral.STATUS == (ral.STATUS & (~ahb.HWDATA)));
    endproperty
    
    assert_write_to_status: assert property(write_to_status)
        else `uvm_error("SVA_WR_TO_STATUS",$sformatf("assert_write_to_status failed at %0t", $time));    
        
    // XTP - 6
    property soft_rst_write_cycle; // writing SOFT_RST keeps all CTRL bits stable except itself in the next cycle
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            (ral.CTRL[1] == 0) |-> (ral.CTRL == ral.CTRL & 32'hFFFF_FFFD);
    endproperty 
    
    assert_soft_rst_write_cycle: assert property(soft_rst_write_cycle)
        else `uvm_error("SVA_SOFT_RST_WR_CYCLE",$sformatf("assert_soft_rst_write_cycle failed at %0t", $time));   
    
    // XTP - 9
    property busy_ready_behavior; // busy is 1 and ready is 0 from capture to completion 
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            (ahb.HSEL && apb.PSEL) |-> (ral.STATUS[1:0] == 2'b10);
    endproperty
    
    assert_busy_ready_behavior: assert property(busy_ready_behavior)
        else `uvm_error("SVA_BUSY_READY_BEHAV",$sformatf("assert_busy_ready_behavior failed at %0t", $time));
    
    // XTP - 10
    property ctrl_ro; // any write to CTRL register are ignored
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            (ahb.HWRITE && ahb.HADDR == 32'hF00) |-> ($stable(ral.CTRL));
    endproperty;
    
    assert_ctrl_ro: assert property (ctrl_ro)
        else `uvm_error("SVA_CTRL_RO",$sformatf("assert_ctrl_ro failed at %0t", $time));
        
    // XTP - 14 
    property steady_capture; // after the capture PADDR and PWDATA are held stable
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (current_state == SETUP || current_state == ACTIVE) |-> ($stable(apb.PADDR) && $stable(apb.PWDATA));
    endproperty
    
    assert_steady_capture: assert property(steady_capture)
        else `uvm_error("SVA_STEADY_CAPTURE",$sformatf("assert_steady_capture failed at %0t", $time));
    
    // XTP - 17
    property htrans_state_order; // NONSEQ is followed by either SEQ or IDLE (2 IDLES)
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (ahb.HBURST != 3'b0 && ahb.HTRANS == 2'b10) |=> ##[0:1](ahb.HTRANS != 2'b10);
    endproperty
    
    assert_htrans_state_order: assert property(htrans_state_order)
         else `uvm_error("SVA_HTRANS_STATE_ORDER",$sformatf("assert_htrans_state_order failed at %0t", $time));
    
    // XTP - 19    
    property psel_active; // PSEL never drops between SETUP and ACTIVE
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (current_state == SETUP || current_state == ACTIVE) |-> apb.PSEL;
    endproperty
    
    assert_psel_active: assert property(psel_active)
        else `uvm_error("SVA_PSEL_ACTIVE",$sformatf("assert_psel_active failed at %0t", $time));

    // XTP - 19    
    property psel_pen_behavior; // penable never high without psel
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (apb.PENABLE) |-> (apb.PENABLE | apb.PSEL == apb.PSEL) ;
    endproperty
              
    assert_psel_pen_behavior: assert property(psel_pen_behavior)
        else `uvm_error("SVA_PSEL_PEN_BEHAV",$sformatf("assert_psel_pen_behavior failed at %0t", $time));
    
    // XTP - 20
    property stall_transfer; // completion held while pready is low
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (!apb.PREADY && current_state == ACTIVE) |-> !ahb.HREADY_OUT;
    endproperty
    
    assert_stall_transfer: assert property(stall_transfer)
        else `uvm_error("SVA_STALL_TRANSFER",$sformatf("assert_stall_transfer failed at %0t", $time));
    
    // XTP - 21 (change XTP name)
    property pen_lags_psel; // delay between pen and psel enforced
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
             apb.PSEL |=> ##[0:2] apb.PENABLE;
    endproperty
    
    assert_pen_lags_psel: assert property(pen_lags_psel)
        else `uvm_error("SVA_PEN_LAGS_PSEL",$sformatf("assert_pen_lags_psel failed at %0t", $time));
    
    // XTP - 25 (change XTP name)
    property hresp_with_hreadyout; // hresp follows the hreadyout clock when an error occurs
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            ahb.HRESP |=> ahb.HRESP == ahb.HREADY_OUT;
    endproperty
      
    assert_hresp_with_hreadyout: assert property(hresp_with_hreadyout)
        else `uvm_error("SVA_HRESP_WITH_HREADYOUT",$sformatf("assert_hresp_with_hreadyout failed at %0t", $time));
    
    // XTP - 29
    property err_source_detected; // HRESP lags PSLVERR when an error is found
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            apb.PSLVERR |=> ahb.HRESP;
    endproperty
    
    assert_err_source_detected: assert property(err_source_detected)
        else `uvm_error("SVA_ERR_SOURCE_DETECT",$sformatf("assert_err_source_detected failed at %0t", $time));
    
endmodule
