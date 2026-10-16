`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/14/2026 11:01:03 AM
// Design Name: 
// Module Name: assertions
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


module assertions(
    ahb_if ahb,
    apb_if apb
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
        if(ahb.HSEL && ahb.HREADY_IN && (ahb.HTRANS == 2'b01 || ahb.HTRANS == 2'b11))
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
             (ahb.HREADY_OUT && !apb.PSEL) |=> ((ahb.HADDR == apb.PADDR) && (ahb.HWRITE == apb.PWRITE) && (ahb.HWDATA == apb.PWDATA));
    endproperty
    
    assert_data_path: assert property(data_path)
        else $display("assert_data_path failed at time = %0t", $time);
    
    // XTP - 3 
    property write_to_error; // writing to error_info or error_addr has no affect and returns HRESP = 0;
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            (ahb.HADDR <= 32'hF0C && ahb.HADDR >= 32'hF08 && ahb.HWRITE) |-> (!ahb.HRESP && $stable(ahb.HWDATA));
    endproperty
    
    assert_write_to_error: assert property(write_to_error)
        else $display("assert_write_to_error failed at time = %0t", $time);
        
    
    // XTP - 14 
    property steady_capture; // after the capture PADDR and PWDATA are held stable
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (current_state == SETUP || current_state == ACTIVE) |-> ($stable(apb.PADDR) && $stable(apb.PWDATA));
    endproperty
    
    assert_steady_capture: assert property(steady_capture)
        else $display("assert_steady_capture failed at time = %0t", $time);
    
    // XTP - 17
    property htrans_state_order; // NONSEQ is followed by either SEQ or IDLE (2 IDLES)
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (ahb.HTRANS == 2'b10) |=> ##[0:1](ahb.HTRANS != 2'b10);
    endproperty
    
    assert_htrans_state_order: assert property(htrans_state_order)
         else $display("assert_htrans_state_order failed at time = %0t", $time);
    
    // XTP - 19    
    property psel_active; // PSEL never drops between SETUP and ACTIVE
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (current_state == SETUP || current_state == ACTIVE) |-> apb.PSEL;
    endproperty
    
    assert_psel_active: assert property(psel_active)
        else $display("assert_psel_active failed at time = %0t", $time);

    // XTP - 19    
    property psel_pen_behavior; // penable never high without psel
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (apb.PENABLE) |-> (apb.PENABLE | apb.PSEL == apb.PSEL) ;
    endproperty
              
    assert_psel_pen_behavior: assert property(psel_pen_behavior)
        else $display("assert_psel_pen_behavior failed at time = %0t", $time);
    
    // XTP - 20
    property stall_transfer; // completion held while pready is low
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn) 
            (!apb.PREADY && current_state == ACTIVE) |-> !ahb.HREADY_OUT;
    endproperty
    
    assert_stall_transfer: assert property(stall_transfer)
        else $display("assert_stall_transfer failed at time = %0t", $time);
    
    // XTP - 21 (change XTP name)
    property pen_lags_psel; // delay between pen and psel enforced
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
             apb.PSEL |=> ##[0:2] apb.PENABLE;
    endproperty
    
    assert_pen_lags_psel: assert property(pen_lags_psel)
        else $display("assert_pen_lags_psel failed at time = %0t", $time);
    
    // XTP - 25 (change XTP name)
    property hresp_with_hreadyout; // hresp follows the hreadyout clock when an error occurs
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            ahb.HRESP |=> ahb.HRESP == ahb.HREADY_OUT;
    endproperty
      
    assert_hresp_with_hreadyout: assert property(hresp_with_hreadyout)
        else  $display("assert_hresp_with_hreadyout failed at time = %0t", $time);
    
    // XTP - 29
    property err_source_detected; // HRESP lags PSLVERR when an error is found
        @(posedge ahb.HCLK) disable iff(!ahb.HRESETn)
            apb.PSLVERR |=> ahb.HRESP;
    endproperty
    
    assert_err_source_detected: assert property(err_source_detected)
        else $display("assert_err_source_detected failed at time = %0t", $time);
    
endmodule
