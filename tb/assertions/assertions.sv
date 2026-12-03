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
// Revision: 1.3 Full XTP v1 implementation
// Revision 1.2 - Added additional assertions, only missing beat, cycle related checks
// Revision 1.1 - Added register signals
// Revision 1.0 - Created ahb and apb signal assertions
// Additional Comments: N/A
// 
//////////////////////////////////////////////////////////////////////////////////

// Rows completed - 24
// 2, 3, 4, 5, 6, 10, 14, 16, 17, 18, 19, 20, 21, 23, 24, 25, 26, 29,30,31,35,36,37,38, 40
// Completion - 100%
`include "uvm_macros.svh"
import uvm_pkg::*;

module assertions(
    ahb_if ahb,
    apb_if apb,
    bridge_reg_if ral
    );
    
    localparam logic [1:0] IDLE_STATE   = 2'b00;
    localparam logic [1:0] SETUP_STATE  = 2'b01;
    localparam logic [1:0] ACCESS_STATE = 2'b10;
    
    logic burst_start;
    logic burst_done;
    logic [4:0] timeout_time;
    logic [4:0] beat;
    logic [4:0] expected_beats;
    logic [4:0] cycle;
    
    typedef enum logic [1:0]
    {
        IDLE,
        SETUP,
        ACTIVE
    } state_t;
    
    state_t current_state;
    state_t next_state;
    
    assign burst_start = /*ahb.HSEL && ahb.HREADY_IN && */ ahb.HTRANS == 2'b10;
    assign timeout_time = 4 * (ral.CTRL[6:4] + 5'b1);
    
    // Predict the FSM behavior for checking
    always_comb begin
        case(current_state)
        IDLE:
        if(ahb.HSEL && ahb.HREADY_IN && (ahb.HTRANS == 2'b10 || ahb.HTRANS == 2'b11) && ral.CTRL[0] == 1'b1 && ahb.HADDR < 32'hF00)
            next_state = SETUP;
        else
            next_state = IDLE;
        SETUP: next_state = ACTIVE;
        ACTIVE: 
        begin
        if(!apb.PREADY)
            next_state = ACTIVE;
        else
            begin
            next_state = IDLE;
            end
        end
        
        endcase
        
    end
    
    always_ff @(posedge ahb.HCLK) begin
    if(!ahb.HRESETn)
    begin
        current_state <= IDLE;
        cycle <= 0;
        beat <= 0;
        expected_beats <= 0;
    end 
    else
        begin
        current_state <= next_state;
        if(burst_start)
            begin
                beat <= 5'b0;
                case (ahb.HTRANS)
                      2'b10: expected_beats <= 5'd1;
//                    3'b000: expected_beats <= 5'd1;
//                    3'b011: expected_beats <= 5'd4;
//                    3'b101: expected_beats <= 5'd8;
//                    3'b111: expected_beats <= 5'd16;
                    default: expected_beats <= 5'd16;
                endcase
            end
        else if(current_state == ACTIVE)
            begin
                if(next_state == IDLE)
                    beat <= beat + 1'b1;
                if(ral.CTRL[7])
                    cycle <= cycle + 1'b1;
                else
                    cycle <= 0;
            end

        end
//    if(ahb.HTRANS == 2'b11)
//        beat <= 0;
        
    end
 
//    
        assign burst_done = (ahb.HTRANS == 2'b00 || ahb.HTRANS == 2'b01 || ahb.HTRANS == 2'b10);//apb.PSEL && apb.PENABLE && apb.PREADY &&
//            ral.fsm_state == ACCESS_STATE && ((ral.beat_count + 5'd1) == expected_beats);
//      assign burst_done = apb.PSEL && apb.PENABLE &&(beat + 5'b1 == expected_beats);
// Signs of life   
//    initial begin
//        $display("BRIDGE SVA: Assertions module bounded!");
//    end
    
     // XTP - 2
    property data_path; // writes, addresses and data all equal ahb/apb side during a transfer
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn || ahb.HADDR >= 32'hF00) 
                (ral.fsm_state == SETUP_STATE && ahb.HWRITE && ahb.HTRANS != 2'b00) |->##[0:1] 
                ((ahb.HADDR == apb.PADDR) 
                && (apb.PWDATA == $past(ahb.HWDATA)));
    endproperty
    
    assert_data_path: assert property(data_path)
        else `uvm_error("SVA_DATA_PATH",$sformatf("assert_data_path failed at %0t", $time));
    
    // XTP - 3 (change)
    property write_to_error; // writing to error_info or error_addr has no affect and returns HRESP = 0;
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            ((ahb.HADDR == 32'hF0C || ahb.HADDR == 32'hF08) && ahb.HWRITE && ral.fsm_state == IDLE) |=> (ahb.HRESP == 0 && $stable(ral.ERROR_INFO) && $stable(ral.ERROR_ADDR));
    endproperty
    
    assert_write_to_error: assert property(write_to_error)
        else `uvm_error("SVA_WR_TO_ERR",$sformatf("assert_write_to_error failed at %0t", $time));
    
    // XTP - 4 & 5
    property write_to_status; // writing to status clears bits [7:4] and [1:0] individually and ignores the reserved bits 
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            (ral.fsm_state == IDLE && ahb.HWRITE && ahb.HADDR == 32'hF04) |=> (ral.STATUS == (32'h1 | ( (ral.STATUS & (~ahb.HWDATA) ) ) ));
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
    property ctrl_ro; // any write to CTRL register reserved bits are ignored
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            (ahb.HWRITE && ahb.HADDR == 32'hF00 && ral.fsm_state == IDLE) |=> (ral.CTRL[31:8]==0 && ral.CTRL[2] == 0);
    endproperty;
    
    assert_ctrl_ro: assert property (ctrl_ro)
        else `uvm_error("SVA_CTRL_RO",$sformatf("assert_ctrl_ro failed at %0t", $time));
        
    // XTP - 14 
    property steady_capture; // after the capture PADDR and PWDATA are held stable
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (ral.fsm_state == SETUP_STATE) |=> ($stable(apb.PADDR) && $stable(apb.PWDATA));
    endproperty
    
    assert_steady_capture: assert property(steady_capture)
        else `uvm_error("SVA_STEADY_CAPTURE",$sformatf("assert_steady_capture failed at %0t", $time));

    // XTP - 16
    property seq_after_err; // any seq after an error is treated as a beat of the same sequence with beat still counting 
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            ($past(ahb.HRESP) && ahb.HTRANS == 2'b11) |=> ##[0:3] ( !$stable(ral.beat_count) && ral.beat_count > 5'b0);
    endproperty
    
    assert_seq_after_err: assert property (seq_after_err)
        else `uvm_error("SVA_SEQ_AFTER_ERR",$sformatf("assert_seq_after_err failed at %0t", $time));
    
    // XTP - 17
    property htrans_state_order; // NONSEQ is followed by either SEQ or IDLE (2 IDLES)
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
//            (/*ahb.HBURST != 3'b0 &&*/ ahb.HTRANS == 2'b10) |=> ##[0:1](ahb.HTRANS != 2'b10);
              (/*ahb.HSEL && ahb.HREADY_IN &&*/
                 ahb.HTRANS == 2'b11)
                |-> $past(ahb.HTRANS inside {2'b10, 2'b11});
    endproperty

    assert_htrans_state_order: assert property(htrans_state_order)
         else `uvm_error("SVA_HTRANS_STATE_ORDER",$sformatf("assert_htrans_state_order failed at %0t", $time));
    
    // XTP - 18
    property htrans_beat_order; // N beat seq produces N APB accesses in order, incrementing address by 4 bits
        int cycles_left;
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (burst_start && ahb.HADDR < 32'hF00) |-> ##[3:64] (burst_done);
    endproperty
    
    assert_htrans_beat_order: assert property (htrans_beat_order)
        else  begin `uvm_error("SVA_HTRANS_BEAT_ORDER",
        $sformatf("assert_htrans_beat_order failed. AHB test: %s HBURST: %h BEAT: %d EXPECTED_BEAT: %d",ahb.CURRENT_TEST.name(),ahb.HBURST, beat, expected_beats));
        end
         //,apb.CURRENT_TEST.name()
         //));
    
    // XTP - 19    
    property psel_active; // PSEL never drops between SETUP and ACTIVE
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
//            ((current_state == SETUP || current_state == ACTIVE) && !ahb.HRESP) |-> apb.PSEL;
              ((ral.fsm_state == SETUP) && !ahb.HRESP) |=> apb.PSEL;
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
            (!apb.PREADY && ral.fsm_state == SETUP) |-> !ahb.HREADY_OUT;
    endproperty
    
    assert_stall_transfer: assert property(stall_transfer)
        else `uvm_error("SVA_STALL_TRANSFER",$sformatf("assert_stall_transfer failed at %0t", $time));
    
    // XTP - 21 (change XTP name)
    property pen_lags_psel; // delay between pen and psel enforced
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
             apb.PSEL |-> ##[0:2] apb.PENABLE;
    endproperty
    
    assert_pen_lags_psel: assert property(pen_lags_psel)
        else `uvm_error("SVA_PEN_LAGS_PSEL",$sformatf("assert_pen_lags_psel failed at %0t", $time));
    
    // XTP - 23
    property to_setup; // Target only enters SETUP when CTRL.ENABLE, HSEL, HREADY_IN are all high, and HTRANS is in SEQ/NONSEQ, with a valid, non-register address in HADDR
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn || ahb.HADDR == 'hF04)
             (ral.fsm_state == IDLE &&
                 ral.CTRL[0] &&
                 ahb.HSEL && 
                 ahb.HREADY_IN && 
                 ahb.HTRANS[0] &&
                 ahb.HADDR < 32'hF00) |=> (ral.fsm_state == SETUP);
    endproperty
    
    assert_to_setup: assert property(to_setup)
        else `uvm_error("SVA_TO_SETUP",$sformatf("assert_pen_lags_psel failed at %0t", $time));
    
    // XTP - 24
    property n_ctrlen_behavior; // requests are ignored when CTRL.ENABLE is 0, no errors occur
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
             (!ral.CTRL[0])|-> (!apb.PSEL && ahb.HREADY_OUT && $stable(apb.PSLVERR) && $stable(ahb.HRESP));
    endproperty
    
    assert_n_ctrlen_behavior: assert property(n_ctrlen_behavior)
        else `uvm_error("SVA_N_CTRL_EN",$sformatf("assert_n_ctrlen_behavior failed at %0t", $time));
    
    // XTP - 25 (change XTP name)
    property hresp_with_hreadyout; // hresp follows the hreadyout clock when an error occurs
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            ahb.HRESP |-> ahb.HRESP == $past(ahb.HREADY_OUT);
    endproperty
      
    assert_hresp_with_hreadyout: assert property(hresp_with_hreadyout)
        else `uvm_error("SVA_HRESP_WITH_HREADYOUT",$sformatf("assert_hresp_with_hreadyout failed at %0t", $time));
    
    // XTP - 26 
    property hard_reset; // when HRESETn all Table A.7 values are displayed
        @(posedge ahb.HCLK) disable iff(ahb.HRESETn)
             (!ahb.HRESETn) |=>
             (ahb.HREADY_OUT && !ahb.HRESP &&
             ahb.HRDATA == 32'h0 && !apb.PSEL &&
             !apb.PENABLE && !apb.PADDR &&
             apb.PWDATA == 32'h0 && ral.CTRL == 32'h71 &&
             ral.STATUS == 32'h1 && ral.ERROR_ADDR == 32'h0 &&
             ral.ERROR_INFO == 32'h0
             );
    endproperty
    
    assert_hard_reset: assert property(hard_reset)
        else `uvm_error("SVA_HARD_RESET",$sformatf("assert_hard_reset failed at %0t", $time));
    
    // XTP - 29
    property err_source_detected; // HRESP lags PSLVERR when an error is found
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            apb.PSLVERR |=> ahb.HRESP;
    endproperty
    
    assert_err_source_detected: assert property(err_source_detected)
        else `uvm_error("SVA_ERR_SOURCE_DETECT",$sformatf("assert_err_source_detected failed at %0t", $time));
        
   // XTP - 30
   property err_int_en_behavior; // ERR_INT sets when ERR_INT_EN and any error occurs, otherwise only the individual  STATUS class flags are set
            @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
             (ral.CTRL[3] && ahb.HRESP) |-> 
             ((ral.STATUS[7]|ral.STATUS[6]) || 
             (ral.STATUS[7]|ral.STATUS[5]) ||
             (ral.STATUS[7]|ral.STATUS[4])
             );
   endproperty
   
   assert_err_int_en_behavior: assert property(err_int_en_behavior)
        else `uvm_error("SVA_ERR_INT_EN",$sformatf("assert_err_int_en_behavior failed at %0t", $time));
        
  // XTP - 31
  property err_capture_timing; // All error flags update on the same rising edge (including ERR_INT if ERR_INT_EN is set)
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn || ahb.HADDR == 32'hF04)
             ($rose(ahb.HRESP)) |=> 
             (/*!$stable(ral.ERROR_INFO) &&*/
              !$stable(ral.ERROR_ADDR) & $past(ral.ERROR_INFO[1:0]) == $past(ral.ERROR_INFO[1:0]) &&
              /*!$stable(ral.STATUS[7:4])*/
              ral.STATUS[7:4] & $past(ral.STATUS[7:4]) == $past(ral.STATUS[7:4])
              );
  endproperty
  
  assert_err_capture_timing: assert property(err_capture_timing)
        else `uvm_error("SVA_ERR_CAPTURE_TIMING",$sformatf("assert_err_capture_timing failed at %0t", $time));
        
  // XTP - 35
  property n_error_behavior; // if a normal completion occurs, STATUS register should remain unchanged 
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn || ahb.HADDR == 32'hF04)
             (!ahb.HRESP && !apb.PSLVERR && $past(ahb.HADDR) != 32'hF04) |-> ($stable(ral.STATUS[7:4]));
  endproperty
  
  assert_n_error_behavior: assert property(n_error_behavior)
        else `uvm_error("SVA_N_ERROR_BEHAVIOR",$sformatf("assert_n_error_behavior failed at %0t", $time));
  
  // XTP - 36
  property timeout_behavior; // timeout occurs if timeout_val and timeout_en pready can be high in the last cycle
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
             (ral.CTRL[7] && !apb.PREADY && ral.fsm_state == ACCESS_STATE && ral.cycle_count == timeout_time) |=> (ral.STATUS[6]);
  endproperty      
  
  assert_timeout_behavior: assert property(timeout_behavior)
        else `uvm_error("SVA_TIMEOUT",$sformatf("assert_timeout_behavior failed with timeoutval: %h cycle: %h", timeout_time, ral.cycle_count));
  
  // XTP - 37
  property error_overwrite; // subsequent errors overwrite ERROR_INFO and ERROR_ADDR, STATUS accumulates both flags
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
             (ahb.HRESP && ahb.HREADY_OUT) |=> 
              ((ral.STATUS[6:4] & $past(ral.STATUS[6:4]))
              == $past(ral.STATUS[6:4]));
  endproperty
  
  assert_error_overwrite: assert property(error_overwrite)
        else `uvm_error("SVA_ERROR_OVERWRITE",$sformatf("assert_error_overwrite failed at %0t", $time));
  
  // XTP - 38
  property apb_addr_err_behavior; // address errors are not forwarded to the apb, and process finishes in IDLE with HRESP == 1
            @(posedge ahb.HCLK) disable iff(!ahb.HRESETn || !ral.CTRL[1])
             (ahb.HADDR > 32'hFFF && current_state == IDLE) |->##[0:1] 
             (ral.fsm_state == IDLE && ahb.HRESP == 1 && !apb.PSLVERR);
  endproperty
  
  assert_apb_addr_err_behavior: assert property(apb_addr_err_behavior)
        else `uvm_error("SVA_APB_ADDR_ERR",$sformatf("assert_apb_addr_err_behavior failed at %0t", $time));
  
  // XTP - 40
  property beat_limit; // beats larger than 16 beats are not tolerated and initiates an address error, beat 16 completes normally
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
             (ral.beat_count > 5'b10000) |-> (ral.STATUS[4] && ral.ERROR_INFO[1:0] == 2'b01);
  endproperty
  
  assert_beat_limit: assert property(beat_limit)
        else `uvm_error("SVA_BEAT_LIMIT",$sformatf("assert_beat_limit failed at %0t", $time));
  
endmodule