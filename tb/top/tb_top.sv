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
    import test_pkg::*;
    
    
    bit SHUFFLE_EN = 0;
    
    bit clk;
    always #5 clk = ~clk;
    
    ahb_if ahb_vif (clk);
    apb_if apb_vif (clk);
    
    bridge_reg_if reg_if(clk);
    
    ahb_apb_bridge dut (
    // AHB PINS
        .HCLK       (clk),
        .HRESETn    (ahb_vif.HRESETn),
        .HWRITE     (ahb_vif.HWRITE),
        .HSEL       (ahb_vif.HSEL),
        .HREADY_IN  (ahb_vif.HREADY_IN),
        .HTRANS     (ahb_vif.HTRANS),
        .HSIZE      (ahb_vif.HSIZE),
        .HBURST     (ahb_vif.HBURST),
        .HADDR      (ahb_vif.HADDR),
        .HWDATA     (ahb_vif.HWDATA),
        .HREADY_OUT (ahb_vif.HREADY_OUT),
        .HRESP      (ahb_vif.HRESP),
        .HRDATA     (ahb_vif.HRDATA),
        
    // APB PINS
        .PRESETn    (apb_vif.PRESETn),
        .PADDR      (apb_vif.PADDR),
        .PWDATA     (apb_vif.PWDATA),
        .PSEL       (apb_vif.PSEL),
        .PENABLE    (apb_vif.PENABLE),
        .PWRITE     (apb_vif.PWRITE),
        .PRDATA     (apb_vif.PRDATA),
        .PREADY     (apb_vif.PREADY),
        .PSLVERR    (apb_vif.PSLVERR)
    );
    
    assign reg_if.CTRL = ahb_apb_bridge.ctrl_reg;
    assign reg_if.STATUS = ahb_apb_bridge.status_value;
    assign reg_if.ERROR_ADDR = ahb_apb_bridge.error_addr_reg;
    assign reg_if.ERROR_INFO = ahb_apb_bridge.error_info_reg;
    
    //added signals
    assign reg_if.fsm_state = ahb_apb_bridge.state;
    assign reg_if.cycle_count = ahb_apb_bridge.wait_count;
    assign reg_if.beat_count = ahb_apb_bridge.beat_count;
    
    initial begin
        uvm_config_db#(virtual ahb_if)::set(null, "*", "ahb_vif", ahb_vif);
        uvm_config_db#(virtual apb_if)::set(null, "*", "apb_vif", apb_vif);
        uvm_config_db#(virtual bridge_reg_if)::set(null, "*", "reg_vif", reg_if);
        uvm_config_db#(bit)::set(null, "*", "shuffle_en", SHUFFLE_EN); 
        
//////////////////////////////////////
//  set_property -name {xsim.simulate.xsim.more_options} -value {-sv_seed 685249580} -objects [get_filesets sim_1]
//////////////////////////////////////

        //Karsten Tests
//        run_test("address_error_test"); //PASSED 
//        run_test("mid_reset_test"); // FAILED, POTENTIAL MUTATION WHEN READING AFTER RESET
//        run_test("multi_reset_test"); //PASSED
//        run_test("multi_transfer_test"); //PASSED
//        run_test("register_transfer_test"); // PASSED
//        run_test("single_read_test"); //PASSED
//        run_test("single_write_test"); //PASSED
        
            //Library Test
//            run_test("lib_test");        
        // Luther Tests
//          run_test("soft_reset_mid_transfer_test");
//          run_test("soft_reset_test");
//        run_test("stall_transfer_test"); // PASSED
//        run_test("target_error_init_test"); // FAILED, doesn't seem to flag the PSLVERR flag
        run_test("timeout_error_init_test"); // cannot run
//        run_test("timeout_stall_test"); // PASSED, only when CTRL[7] == 0, might need to be added
//        run_test("write_read_read_stall_test"); // FAILED, test appears null when running
//        run_test("mid_beat_en_test"); // FAILED, test appears to not clear enable CTRL[0] must also end in finished transfer to display UVM report
          
        run_test();
        
    end
    
        bind top assertions sva_checker
        (
           .ahb(ahb_vif),
           .apb(apb_vif),
           .ral(reg_if)
        );
        

endmodule