`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Engineer: Steven Main
// 
// Create Date: 11/05/2026 
// Class Name: bridge_reference_model_rewrite
// Target Devices: ahb_monitor.sv, apb_monitor.sv, bridge_scoreboard.sv, bridge_reg_block.sv
// Description: This reference model uses transaction-level modeling (TLM) in order
//      to take transactions from the ahb and apb and compare them against their predicted
//      values according to the product spec. Additionally, the register values are taken from
//      the RAL model and checked against a register interface.
// 
// Dependencies: ahb_monitor.sv, apb_monitor.sv, bridge_scoreboard.sv, bridge_env.sv,
//      bridge_reg_block.sv
//
// Revision: 0.01 - File Created
// Additional Comments: BEAT field needs to be added and tracked
// 
//////////////////////////////////////////////////////////////////////////////////
`include "uvm_macros.svh"


`uvm_analysis_imp_decl(_ahb)
`uvm_analysis_imp_decl(_apb)
	
class bridge_reference_model extends uvm_component;

    `uvm_component_utils(bridge_reference_model)
	
	uvm_analysis_imp_ahb#(ahb_seq_item, bridge_reference_model) ahb_in;
	uvm_analysis_imp_apb#(apb_seq_item, bridge_reference_model) apb_in;
	uvm_analysis_port#(ahb_seq_item) ahb_expected_out;
	uvm_analysis_port#(apb_seq_item) apb_expected_out;
	
    function new(string name, uvm_component parent);
		super.new(name, parent);
		
		ahb_in = new("ahb_in", this);
		apb_in = new("apb_in", this);
		
		apb_expected_out = new("apb_expected_out", this);
		ahb_expected_out = new("ahb_expected_out", this);
	endfunction
    
    virtual bridge_reg_if reg_vif;
    
    function void build_phase(uvm_phase phase); 
        super.build_phase(phase);
        if (!uvm_config_db#(virtual bridge_reg_if)::get(this, "", "reg_vif", reg_vif))
            `uvm_fatal("REG_IF", "Register interface not found")
        
    endfunction


    apb_seq_item exp_apb;
    ahb_seq_item exp_ahb;
    bridge_reg_block ral_model;
    
    apb_seq_item exp_apb_copy;
    ahb_seq_item exp_ahb_copy;
    
    apb_seq_item stored_apb;
  
    typedef enum logic[1:0] 
    {HTRANS_IDLE = 2'b00, 
     HTRANS_IDLE_2 = 2'b01, 
     HTRANS_NONSEQ = 2'b10, 
     HTRANS_SEQ = 2'b11
    } htrans_state;  
    
    typedef enum logic[1:0]
    {FSM_IDLE, 
     FSM_SETUP,
     FSM_ACTIVE//,
//     FSM_COMPLETE
    } fsm_state;
    
    fsm_state current_state;
    
    virtual function void write_apb(apb_seq_item tr);
    
        if (tr == null)
            `uvm_fatal("NULL_APB", "Received null APB transaction")

        if (!(tr.sel && tr.enable && tr.ready))
            return;
    
        stored_apb = apb_seq_item::type_id::create("stored_apb");
        stored_apb.copy(tr);

    endfunction
    
    virtual function void write_ahb(ahb_seq_item tr);
    
    if (!tr.HRESETn)begin
        predict_reset(tr);
        return;
    end
    
    if (reg_vif.CTRL[1])begin
        ral_model.CTRL.predict(1'b1);
        predict_reset(tr);
        return;
    end
    
     //Target side error observed
    if( stored_apb != null && exp_apb.slverr != null)begin
    if ( stored_apb.slverr )begin
        exp_apb.slverr = 1;
    end
    end    
    
//    if (!tr.HREADY_IN || !tr.HSEL)
//        return;
    
    process_ahb_request(tr);
    
    endfunction
    
    function void predict_reset(ahb_seq_item tr); begin
    
        exp_apb = apb_seq_item::type_id::create("exp_apb");
		exp_ahb = ahb_seq_item::type_id::create("exp_ahb");
    
        ral_model.reset();
        current_state = FSM_IDLE;
        
        if(exp_apb != null)begin
        exp_apb.sel = 0;
		exp_apb.enable = 0;
		exp_apb.addr = 0;
		exp_apb.wdata = 0;
		exp_apb.rdata = 0;
		end
		
		if(exp_ahb != null) begin
		exp_ahb.HREADY_OUT = 1;
		exp_ahb.HRESP = 0;
		exp_ahb.HRDATA = 0;
		exp_ahb.HTRANS = HTRANS_IDLE;
		end
		
    end
    endfunction
    
    function void process_ahb_request(ahb_seq_item tr);
    
		case(current_state)
        FSM_IDLE: begin
        
            if(tr.HSEL && tr.HREADY_IN && (tr.HTRANS == HTRANS_NONSEQ || tr.HTRANS == HTRANS_SEQ) )begin
                  if(tr.HADDR >= 32'h0 && tr.HADDR < 32'hF00  && reg_vif.CTRL[0])begin
                                                                        
                      exp_apb = apb_seq_item::type_id::create("exp_apb");
		              exp_ahb = ahb_seq_item::type_id::create("exp_ahb");  
       
		              current_state = FSM_SETUP;
		              
		              end
//                  else if(tr.HADDR <= 32'hFFF)
//                      process_register_access(tr);
//                  else
//                      process_addr_err(tr); 
            end
            else begin
                 if(exp_ahb != null)
                    exp_ahb.HREADY_OUT = 1;
                 
                 if(exp_apb != null)
                    exp_apb.sel = 0;
            end
            
        end
        FSM_SETUP:begin
        
            if(tr.HWRITE)
                exp_apb.wdata = tr.HWDATA;
            exp_apb.addr = tr.HADDR;
            exp_apb.write = tr.HWRITE;
            exp_apb.sel = 0;
            exp_apb.enable = 0;
            
            current_state = FSM_ACTIVE;
        end
        FSM_ACTIVE:begin
//            if(!(beat == expected_beats))begin
            exp_apb.slverr = 0;
            exp_apb.enable = 1;
            exp_ahb.HREADY_OUT = 1;
            exp_apb.sel = 1;
            if(stored_apb != null)begin
            if(stored_apb.ready)begin

            exp_ahb.HRESP = stored_apb.slverr;

            exp_ahb.HRDATA = stored_apb.rdata;
            
            end
            end


//            else begin
            
            
//            end
            
//              exp_apb_copy = apb_seq_item::type_id::create("exp_apb_copy");
//              exp_ahb_copy = ahb_seq_item::type_id::create("exp_ahb_copy");
            
//              // Copy the predicted values
//              exp_apb_copy.copy(exp_apb);
//              exp_ahb_copy.copy(exp_ahb);
            
//              // Publish the copies to the scoreboard
//              apb_expected_out.write(exp_apb_copy);
//              ahb_expected_out.write(exp_ahb_copy);
            
//                current_state = FSM_COMPLETE;       
                
                apb_expected_out.write(exp_apb);
                ahb_expected_out.write(exp_ahb);
                
                current_state = FSM_IDLE;   
                
//            end
//            else 
        end
//        FSM_COMPLETE:begin
        
//            apb_expected_out.write(exp_apb);
//            ahb_expected_out.write(exp_ahb);
            
//            current_state = FSM_IDLE;        

//        end
        
        endcase
		  
    endfunction
    
//    function void process_transfer(ahb_seq_item tr);begin
    
        
        
        
    
//        end
//    endfunction

endclass
