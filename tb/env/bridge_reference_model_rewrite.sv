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
// Revision: 2.0 Fully sychronized and working with all tests 12/3
//  1.12 Addtional edits
//  1.11 More edits based on testing
//  1.1 Some changes, revealed in mutation checking
//  1.0 Full implementation, awaiting full test scope
// Revision 0.01 - File Created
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
    
    logic [4:0] beat;
    logic [5:0] cycle;
    logic [5:0] timeout_decode;
    logic soft_reset;
  
    typedef enum logic[1:0] 
    {HTRANS_IDLE = 2'b00, 
     HTRANS_IDLE_2 = 2'b01, 
     HTRANS_NONSEQ = 2'b10, 
     HTRANS_SEQ = 2'b11
    } htrans_state;  
    
    typedef enum logic[1:0]
    {FSM_IDLE, 
     FSM_SETUP,
     FSM_ACTIVE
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
    
    // Track AHB burst beats
    if (current_state == FSM_IDLE &&
        tr.HSEL &&
        tr.HREADY_IN &&
        tr.HREADY_OUT) begin
    
        case (tr.HTRANS)
            
            HTRANS_IDLE: begin
                beat = 5'd0;
            end
            
            HTRANS_NONSEQ: begin
                beat = 5'd0;
            end
    
            HTRANS_SEQ: begin
                if (beat < 5'd16)
                    beat = beat + 5'd1;
            end
    
            default: begin
                // Nothin
            end
    
        endcase
    end
   
    if (!tr.HRESETn)begin
        predict_reset(tr);
        ral_model.CTRL.reset();
        soft_reset = 0;
        return;
    end
    
    if (soft_reset)begin
        predict_reset(tr);
        soft_reset = 0;
        return;
    end
    
    timeout_decode = 4 * (reg_vif.CTRL[6:4] + 1);
    
     //Target side error read
    if( stored_apb != null)begin
        if ( stored_apb.slverr )begin
            if(exp_apb == null)
                exp_apb = apb_seq_item::type_id::create("exp_apb");
            exp_apb.slverr = 1;
        end
    end    

    
    process_ahb_request(tr);
    
    endfunction
    
    function void predict_reset(ahb_seq_item tr); begin
    
    
        if(exp_ahb == null)
            exp_ahb = ahb_seq_item::type_id::create("exp_ahb");
        if(exp_apb == null)
            exp_apb = apb_seq_item::type_id::create("exp_apb");
    
        ral_model.STATUS.reset();
        ral_model.ERROR_INFO.reset();
        ral_model.ERROR_ADDR.reset();
        
        current_state = FSM_IDLE;
        beat = 4'b0;
        cycle = 6'b0;
        
        if( stored_apb != null)
            stored_apb = null;
        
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
                  
                   //beat overflow handling 
                  if(beat >= 5'd16 && tr.HTRANS == HTRANS_SEQ)begin
                        process_addr_err(tr);
                        return;
                  end
                   if(tr.HADDR >= 32'h0 && tr.HADDR < 32'hF00  && reg_vif.CTRL[0])begin
		              
		            void'(ral_model.STATUS.READY.predict(1'b1));
                    void'(ral_model.STATUS.BUSY.predict(1'b0));
		              
		              if(tr.HRESETn && !reg_vif.CTRL[1])begin
                          exp_apb = apb_seq_item::type_id::create("exp_apb");
                          exp_ahb = ahb_seq_item::type_id::create("exp_ahb");
		              end 
		              
		              exp_apb.addr = tr.HADDR;
                      exp_apb.write = tr.HWRITE;
                      
                      exp_apb.wdata = tr.HWDATA;
		              
		              current_state = FSM_SETUP;
		              
		              end
                  else if(tr.HADDR <= 32'hFFF)begin
                      ral_model.STATUS.READY.predict(1'b0);
                      ral_model.STATUS.BUSY.predict(1'b1);
                      process_register_access(tr);
                  end
                  else if(tr.HADDR > 32'hFFF)begin
                      process_addr_err(tr); 

                  end
                           
            end
            else begin
                 
                 if(tr.HADDR > 32'hFFF)begin
                      process_addr_err(tr); 
                  end
            
                 if(exp_ahb != null)
                    exp_ahb.HREADY_OUT = 1;

                 if(exp_apb != null)
                    exp_apb.sel = 0;
                    
                   void'(ral_model.STATUS.READY.predict(1'b1));
                   void'(ral_model.STATUS.BUSY.predict(1'b0));
            end
            
        end
        FSM_SETUP:begin
        
            exp_apb.enable = 0;
            
            void'(ral_model.STATUS.READY.predict(1'b0));
            void'(ral_model.STATUS.BUSY.predict(1'b1));
            
            current_state = FSM_ACTIVE;
        end
        FSM_ACTIVE:begin
            
            exp_apb.enable = 1;
            exp_apb.sel = 1;
        
            if(stored_apb != null)begin
                if(stored_apb.ready)begin
                    
                    // deassert pslverr
                    exp_apb.slverr = 0;

                    // target error handling
                    if(stored_apb.slverr)begin
                        exp_ahb.HRESP = stored_apb.slverr;
                        
                        void'(ral_model.ERROR_ADDR.predict(/*tr.HADDR*/ exp_apb.addr));
                        void'(ral_model.ERROR_INFO.CLASS.predict(2'b11));
                        void'(ral_model.ERROR_INFO.DIR.predict(/*tr.HWRITE*/ exp_apb.write));
                        void'(ral_model.ERROR_INFO.BEAT.predict((beat >= 5'd16) ? 4'hF : beat[3:0]));
                        void'(ral_model.STATUS.PSLVERR.predict(1'b1));
                        if(reg_vif.CTRL[3])
                            void'(ral_model.STATUS.ERR_INT.predict(1'b1));
                        
                        
                        
                    end
                    if(exp_ahb.HADDR < 32'hF00 && !exp_apb.write)
                        exp_ahb.HRDATA = stored_apb.rdata;
                    else
                        exp_ahb.HRDATA = 0;
                     
                    exp_ahb.HREADY_OUT = 1;
                    exp_apb.sel = 1;
                    exp_apb.ready = 1;
                    
                    current_state = FSM_IDLE;
                    
                    if(tr.HRESETn)begin 
                        void'(ral_model.STATUS.READY.predict(1'b1));
                        void'(ral_model.STATUS.BUSY.predict(1'b0));
                        
                    end
                        
                    check_ctrl_register();
                    check_status_register();
                    check_error_addr_register();
                    check_error_info_register();
                    
                    apb_expected_out.write(exp_apb);
                    ahb_expected_out.write(exp_ahb);
                    
                    stored_apb = null;
                    
                    if(reg_vif.CTRL[7])
                        cycle = cycle + 1;
                    end
                    
                end
                else begin
                
                    // Timeout error handling
                    if(timeout_decode <= 4*(cycle + 1) && reg_vif.CTRL[7])begin
                        exp_ahb.HREADY_OUT = 1;
                        exp_ahb.HRESP = 1;
                        exp_apb.sel = 0;
                        exp_apb.ready = 0;
                        
                        ral_model.ERROR_ADDR.predict(/*tr.HADDR*/exp_apb.addr);
                        ral_model.ERROR_INFO.CLASS.predict(2'b10);
                        ral_model.ERROR_INFO.DIR.predict(/*tr.HWRITE*/exp_apb.write);
                        ral_model.ERROR_INFO.BEAT.predict((beat >= 5'd16) ? 4'hF : beat[3:0]);
                        ral_model.STATUS.TIMEOUT_ERR.predict(1'b1);
                        if(reg_vif.CTRL[3])
                            void'(ral_model.STATUS.ERR_INT.predict(1'b1));
                        
                        
                        current_state = FSM_IDLE;
                        
                        if(tr.HRESETn)begin
                            void'(ral_model.STATUS.READY.predict(1'b1));
                            void'(ral_model.STATUS.BUSY.predict(1'b0));
                            
                        end
                        
                        
                        check_ctrl_register();
                        check_status_register();
                        check_error_addr_register();
                        check_error_info_register();
                        
                        apb_expected_out.write(exp_apb);
                        ahb_expected_out.write(exp_ahb);
                        
                        stored_apb = null;
                        
                    end
                    if(reg_vif.CTRL[7])
                        cycle = cycle + 1;
                end
            end
        
        endcase
		  
    endfunction
    
    function void process_register_access(ahb_seq_item tr);begin

        if(exp_ahb == null)
            exp_ahb = ahb_seq_item::type_id::create("exp_ahb");
        if(exp_apb == null)
            exp_apb = apb_seq_item::type_id::create("exp_apb");
        
        exp_apb.addr = tr.HADDR;
        exp_apb.write = tr.HWRITE;
    
        if((tr.HADDR >= 32'hF00 && tr.HADDR <= 32'hF0C)) begin
		  
     	      // CTRL Register access
		      if(tr.HADDR == 32'hF00)begin
		          if (!tr.HWRITE)
                      exp_ahb.HRDATA = ral_model.CTRL.get_mirrored_value();
	
                  else if (tr.HWRITE)begin          

                        if (tr.HWDATA[1]) begin
                        soft_reset = 1;
                    end
                    else begin
                        void'(ral_model.CTRL.predict((tr.HWDATA & 32'hF9), -1,UVM_PREDICT_WRITE));
                    end 
		          end
		         
		      end
			  
    	      // STATUS Register access
		      if(tr.HADDR == 32'hF04)begin
		          if (!tr.HWRITE)
		                  exp_ahb.HRDATA = ral_model.STATUS.get_mirrored_value();
		          else if (tr.HWRITE)
                      void'(ral_model.STATUS.predict(tr.HWDATA, -1, UVM_PREDICT_WRITE));
		      end
		      
		      // ERROR_ADDRESS Register access
		      if(tr.HADDR == 32'hF08)begin
		          if (!tr.HWRITE)
                         exp_ahb.HRDATA = ral_model.ERROR_ADDR.get_mirrored_value();
		      end
		      
		      // ERROR_INFO Register access
		      if(tr.HADDR == 32'hF0C)begin
		          if (!tr.HWRITE)
                         exp_ahb.HRDATA = ral_model.ERROR_INFO.get_mirrored_value();
		      end
		 end
		 
    end
    
    endfunction
    
    function void process_addr_err(ahb_seq_item tr);
    
        if(exp_ahb == null)
            exp_ahb = ahb_seq_item::type_id::create("exp_ahb");
        if(exp_apb == null)
            exp_apb = apb_seq_item::type_id::create("exp_apb");
        
        exp_apb.addr = tr.HADDR;
        exp_apb.write = tr.HWRITE;
        
        ral_model.ERROR_ADDR.predict(/*tr.HADDR*/ exp_apb.addr);
        ral_model.ERROR_INFO.CLASS.predict(2'b01);
        ral_model.ERROR_INFO.DIR.predict(/*tr.HWRITE*/ exp_apb.write);
        ral_model.ERROR_INFO.BEAT.predict((beat >= 5'd16) ? 4'hF : beat[3:0]);
        ral_model.STATUS.ADDR_ERR.predict(1'b1);
        
        if(reg_vif.CTRL[3])
           void'(ral_model.STATUS.ERR_INT.predict(1'b1));
        
        
        exp_ahb.HRESP = 1;
        exp_ahb.HREADY_OUT = 1;
        exp_apb.sel = 0;
        
        if(tr.HRESETn)begin
            void'(ral_model.STATUS.READY.predict(1'b1));
            void'(ral_model.STATUS.BUSY.predict(1'b0));
            
        end
        
        check_error_addr_register();
        check_error_info_register();

    endfunction
    
    ///////////////////////////////////////////////////////////////////////////
	// CTRL REGISTER COMPARE
	///////////////////////////////////////////////////////////////////////////
	
    function void check_ctrl_register();
        logic [31:0] expected;
        logic [31:0] actual;
        
        expected = ral_model.CTRL.get_mirrored_value();
        actual = reg_vif.CTRL;
        
        
        if (actual != expected[31:0]) begin
        `uvm_error("CTRL_CHECK",
            $sformatf(
                "CTRL mismatch: expected=%h actual=%h",
                expected,
                actual
             ))
         end
    endfunction

	///////////////////////////////////////////////////////////////////////////
	// STATUS REGISTER COMPARE
	///////////////////////////////////////////////////////////////////////////
    
    function void check_status_register();
        logic [31:0] expected;
        logic [31:0] actual;
        
        
        expected = ral_model.STATUS.get_mirrored_value();
        actual = reg_vif.STATUS;

        if (actual != expected[31:0]) begin
             `uvm_error("STATUS_CHECK",
              $sformatf(
                  "STATUS mismatch: expected=%h actual=%h",
                  expected,
                  actual
               ))
          
         end
         
    endfunction


	///////////////////////////////////////////////////////////////////////////
	// ERROR_ADDR REGISTER COMPARE
	///////////////////////////////////////////////////////////////////////////    

   function void check_error_addr_register();
        logic [31:0] expected;
        logic [31:0] actual;
        
        expected = ral_model.ERROR_ADDR.get_mirrored_value();
        actual = reg_vif.ERROR_ADDR;
        
        if (actual != expected[31:0]) begin
        `uvm_error("ERROR_ADDR CHECK",
            $sformatf(
                "ERROR_ADDR mismatch: expected=%h actual=%h",
                expected,
                actual
             ))
         end
          
    endfunction

	///////////////////////////////////////////////////////////////////////////
	// ERROR_INFO REGISTER COMPARE
	///////////////////////////////////////////////////////////////////////////  
    
   function void check_error_info_register();
        logic [31:0] expected;
        logic [31:0] actual;
        
        
        expected = ral_model.ERROR_INFO.get_mirrored_value();
        actual = reg_vif.ERROR_INFO;
        
        if (actual != expected[31:0]) begin
        `uvm_error("ERROR_INFO CHECK",
            $sformatf(
                "ERROR_INFO mismatch: expected=%h actual=%h",
                expected,
                actual
             ))
         end
    endfunction

endclass
