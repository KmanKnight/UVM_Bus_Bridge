//////////////////////////////////////////////////////////////////////////////////
// Engineer: Steven Main
// 
// Create Date: 10/5/2026 11:01:03 AM
// Class Name: bridge_reference_model
// Target Devices: ahb_monitor.sv, apb_monitor.sv, bridge_scoreboard.sv, bridge_reg_block.sv
// Description: This reference model uses transaction-level modeling (TLM) in order
//      to take transactions from the ahb and apb and compare them against their predicted
//      values according to the product spec. Additionally, the register values are taken from
//      the RAL model and checked against a register interface.
// 
// Dependencies: ahb_monitor.sv, apb_monitor.sv, bridge_scoreboard.sv, bridge_env.sv,
//      bridge_reg_block.sv
//
// Revision: 1.1 - RAL model implemented with predicted and mirrored values
// Revision 1.0 - apb and ahb transactions implemented and some bugs fixed
// Revision 0.01 - File Created
// Additional Comments: BEAT field needs to be added and tracked
// 
//////////////////////////////////////////////////////////////////////////////////
`include "uvm_macros.svh"

class bridge_reference_model extends uvm_component;

	`uvm_component_utils(bridge_reference_model)
	
	uvm_analysis_imp#(ahb_seq_item, bridge_reference_model) ahb_in;
	uvm_analysis_port#(ahb_seq_item) ahb_expected_out;
	uvm_analysis_port#(apb_seq_item) apb_expected_out;
	
	function new(string name, uvm_component parent);
		super.new(name, parent);
		ahb_in = new("ahb_in", this);
		apb_expected_out = new("apb_expected_out", this);
		ahb_expected_out = new("ahb_expected_out", this);
	endfunction
    
    virtual bridge_reg_if reg_vif;
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        if (!uvm_config_db#(virtual bridge_reg_if)::get(this, "", "reg_vif", reg_vif))
            `uvm_fatal("REG_IF", "Register interface not found")
            
    endfunction


    apb_seq_item exp_apb_tr;
    ahb_seq_item exp_ahb_tr;
    bridge_reg_block ral_model;

    logic [1:0] err_class;
    logic[3:0] beat;
    logic [31:0] temp_ctrl;
    logic [31:0] temp_reg;
    logic [31:0] temp_err_inf;
    logic [31:0] temp_err_add;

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
                {"STATUS mismatch: FSM=%s\n",
                 "[STATUS]       EXPECTED  ACTUAL\n",
                 "--------------------------------\n",
                 "READY            %0b        %0b\n",
                 "BUSY             %0b        %0b\n",
                 "Reserved         %0b        %0b\n",
                 "ADDR_ERR         %0b        %0b\n",
                 "PSLVERR          %0b        %0b\n",
                 "TIMEOUT_ERR      %0b        %0b\n",
                 "ERR_INT          %0b        %0b\n",
                 "Reserved         %0b        %0b\n",
                 "--------------------------------\n",
                 "FULL REGISTER    %08h  %08h"},
                 current_state.name(),
                 expected[0], actual[0],
                 expected[1], actual[1],
                 expected[3:2], actual [3:2],
                 expected[4], actual[4],
                 expected[5], actual[5],
                 expected[6], actual[6],
                 expected[7], actual [7],
                 expected[31:8], actual [31:8],
                 expected[31:0],actual ))
          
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
    
	///////////////////////////////////////////////////////////////////////////
	// START OF TRANSACTION PREDICT 
	///////////////////////////////////////////////////////////////////////////      

    function void check_ctrl_register();
        uvm_reg_data_t expected;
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
    
    function void check_status_register();
        uvm_reg_data_t expected;
        logic [31:0] actual;
        
        expected = ral_model.STATUS.get_mirrored_value();
        actual = reg_vif.STATUS;
        
        if (actual != expected[31:0]) begin
         `uvm_error("STATUS_CHECK",
            $sformatf(
                {"STATUS mismatch: FSM=%s\n",
                 "[STATUS]       EXPECTED  ACTUAL\n",
                 "--------------------------------\n",
                 "READY            %0b        %0b\n",
                 "BUSY             %0b        %0b\n",
//                 "Reserved         %0b        %0b\n",
//                 "ADDR_ERR         %0b        %0b\n",
//                 "PSLVERR          %0b        %0b\n",
//                 "TIMEOUT_ERR      %0b        %0b\n",
//                 "ERR_INT          %0b        %0b\n",
//                 "Reserved         %0b        %0b\n",
                 "--------------------------------\n",
                 "FULL REGISTER    %08h  %08h"},
                 current_state.name(),
                 expected[0], actual[0],
                 expected[1], actual[1],
//                 expected[3:2], actual [3:2],
//                 expected[4], actual[4],
//                 expected[5], actual[5],
//                 expected[6], actual[6],
//                 expected[7], actual [7],
//                 expected[31:8], actual [31:8],
                 expected[31:0],actual ))
         
         
         end
         
        
//    )
    endfunction
    
    
   function void check_error_addr_register();
        uvm_reg_data_t expected;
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
        uvm_reg_data_t expected;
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
    
	///////////////////////////////////////////////////////////////////////////
	// START OF TRANSACTION PREDICT 
	///////////////////////////////////////////////////////////////////////////      

	virtual function void write(ahb_seq_item tr);
			  

        if(tr.HTRANS == HTRANS_NONSEQ)
            beat = 4'b0;

        if(tr.HRESP)begin
//          `uvm_warning("Error detected", "Error Capture received")
            ral_model.ERROR_ADDR.predict(tr.HADDR);
            ral_model.ERROR_INFO.DIR.predict(tr.HWRITE);
            ral_model.ERROR_INFO.BEAT.predict(beat);
            ral_model.ERROR_INFO.CLASS.predict(err_class);
			
            exp_ahb_tr.HRESP = 0;
            
			if(reg_vif.CTRL[3])
                ral_model.STATUS.ERR_INT.predict(1'b1);
            
        end
		
		///////////////////////////////////////////////////////////////////////////
		// Hard reset Behavior
		///////////////////////////////////////////////////////////////////////////
		
		if(!tr.HRESETn) begin
          
//          `uvm_warning("HRESETn set", "Entered the reset")
          
          exp_apb_tr = apb_seq_item::type_id::create("exp_apb_tr");
		  exp_ahb_tr = ahb_seq_item::type_id::create("exp_ahb_tr");  
            
		  exp_apb_tr.sel = 0;
		  exp_apb_tr.enable = 0;
		  exp_apb_tr.addr = 0;
		  exp_apb_tr.wdata = 0;
		  exp_apb_tr.rdata = 0;
		  exp_ahb_tr.HREADY_OUT = 1;
		  exp_ahb_tr.HRESP = 0;
		  exp_ahb_tr.HRDATA = 0;
		  exp_ahb_tr.HTRANS = HTRANS_IDLE;
		  current_state = FSM_IDLE;
		  beat = 4'b0;
		  err_class = 2'b0;
		  

          ral_model.reset();
//          if(ral_model.reset())
//          begin
              check_ctrl_register();
              check_status_register();
              check_error_addr_register();
              check_error_info_register();
//          end
          
//          apb_expected_out.write(exp_apb_tr);
//		  ahb_expected_out.write(exp_ahb_tr);
          
		end
		
		////////////////////////////////////////////////////////////////////////////////
		//  Soft Reset
		////////////////////////////////////////////////////////////////////////////////
		
		else if(reg_vif.CTRL[1] == 1'b1)begin
		
              exp_apb_tr.sel = 0;
              exp_apb_tr.enable = 0;
              exp_apb_tr.addr = 0;
              exp_apb_tr.wdata = 0;
              exp_ahb_tr.HREADY_OUT = 1;
              exp_ahb_tr.HRESP = 0;
              exp_ahb_tr.HRDATA = 0;
              exp_ahb_tr.HTRANS = HTRANS_IDLE;
              current_state = FSM_IDLE;
              
              ral_model.reset();
//              if(ral_model.reset())
//              begin
                  check_ctrl_register();
                  check_status_register();
                  check_error_addr_register();
                  check_error_info_register();
//              end

		end
		
		////////////////////////////////////////////////////////////////////////////////////////
		// FSM BEHAVIOR
		////////////////////////////////////////////////////////////////////////////////////////
		
//        begin
		else begin
		case (current_state)
		FSM_IDLE: begin
		//////////////////////////////////////////////////////////////////////////////////////////
		// IDLE
		///////////////////////////////////////////////////////////////////////////////////////////
		
		exp_apb_tr = apb_seq_item::type_id::create("exp_apb_tr");
	    exp_ahb_tr = ahb_seq_item::type_id::create("exp_ahb_tr"); 
		
		if(tr.HSEL && tr.HREADY_IN && (tr.HTRANS == HTRANS_NONSEQ || tr.HTRANS == HTRANS_SEQ))begin
            
//          `uvm_warning("IDLE", "Entered IDLE State")  

		  exp_apb_tr.addr = tr.HADDR;
		  ///////////////////////////////////////////////////////////////////////////////////////
          //IDLE to SETUP (FSM_IDLE)
		  ///////////////////////////////////////////////////////////////////////////////////////
		  if((tr.HADDR < 32'hF00 && tr.HADDR >= 32'h0) &&  (tr.HREADY_OUT))begin
		      if(reg_vif.CTRL[0] == 1'b1)begin // RAL MODEL
		      
              exp_apb_tr.sel = 0;
              exp_apb_tr.write = tr.HWRITE;
              exp_apb_tr.slverr = 0;
              exp_apb_tr.enable = 0;
              
              exp_ahb_tr.HREADY_OUT = 1;
              
              if(ral_model.STATUS.BUSY.predict(1'b0) & ral_model.STATUS.READY.predict(1'b1))
                check_status_register();
              
		      current_state = FSM_SETUP;
              
              end
			  ///////////////////////////////////////////////////////////////////////////////////////
			  //IDLE to IDLE (FSM_IDLE)
			  ///////////////////////////////////////////////////////////////////////////////////////
              else
              current_state = FSM_IDLE;
		      
		  end 
		  
		  ///////////////////////////////////////////////////////////////////////////////
		  // REGISTER ACCESS (FSM_IDLE)
		  ///////////////////////////////////////////////////////////////////////////////
		  
		  else if((tr.HADDR >= 32'hF00 && tr.HADDR <= 32'hF0C)) begin

		  
     	      // CTRL Register access
		      if(tr.HADDR == 32'hF00)begin
		          if (!tr.HWRITE)
                      exp_apb_tr.rdata = ral_model.CTRL.get_mirrored_value();
		          else if (tr.HWRITE)begin		          
                      void'(ral_model.CTRL.predict(tr.HWDATA, -1, UVM_PREDICT_WRITE));
		          end
		      end
			  
    	      // STATUS Register access
		      if(tr.HADDR == 32'hF04)begin
		          if (!tr.HWRITE)
		                  exp_apb_tr.rdata = ral_model.STATUS.get_mirrored_value();
		          else if (tr.HWRITE)
                      void'(ral_model.STATUS.predict(tr.HWDATA & 32'h0000_00F0, -1, UVM_PREDICT_WRITE));
		      end
		      
		      // ERROR_ADDRESS Register access
		      if(tr.HADDR == 32'hF08)begin
		          if (!tr.HWRITE)
                         exp_apb_tr.rdata = ral_model.ERROR_ADDR.get_mirrored_value();
		      end
		      
		      // ERROR_INFO Register access
		      if(tr.HADDR == 32'hF0C)begin
		          if (!tr.HWRITE)
                         exp_apb_tr.rdata = ral_model.ERROR_INFO.get_mirrored_value();
		      end
		      
		      exp_ahb_tr.HREADY_OUT = 1;
		      
		      current_state = FSM_IDLE;
		      

//              if (ral_model.STATUS.BUSY.predict(1'b0) & ral_model.STATUS.READY.predict(1'b1))
//                      check_status_register();
//              check_ctrl_register();
//              check_error_addr_register();
//              check_error_info_register();
                            
		  end
		  
		  // outside of range --> address error handling
		  else if(tr.HADDR > 32'hFFF)begin

		      ral_model.STATUS.ADDR_ERR.predict(1'b1);
		      err_class = 2'b01;
		          
		      exp_apb_tr.sel = 0;
		      exp_ahb_tr.HREADY_OUT = 1;
		      exp_ahb_tr.HRESP = 1;
		      exp_ahb_tr.HTRANS = HTRANS_IDLE;
		      
		      current_state = FSM_IDLE;
		      
		      ral_model.STATUS.BUSY.predict(1'b1);
		      ral_model.STATUS.READY.predict(1'b0);
		       
//              if(ral_model.STATUS.BUSY.predict(1'b0) & ral_model.STATUS.READY.predict(1'b1))
              check_status_register();
              check_ctrl_register();
              check_error_addr_register();
              check_error_info_register();
		      
		      exp_ahb_tr.HRESP = 0;
		      
		      apb_expected_out.write(exp_apb_tr);
		      ahb_expected_out.write(exp_ahb_tr);
		      
		  end
	    end		  
		  // any other combination (Table CL-2) to IDLE
		  else if((tr.HTRANS == HTRANS_IDLE) || (tr.HTRANS == HTRANS_IDLE_2)) begin
		  
		      exp_apb_tr.sel = 0;
		      exp_ahb_tr.HREADY_OUT = 1;
		      
              if (ral_model.STATUS.BUSY.predict(1'b0) & ral_model.STATUS.READY.predict(1'b1))
                   check_status_register();                
              check_ctrl_register();
              check_error_addr_register();
              check_error_info_register();
              		      
		      current_state = FSM_IDLE;
		  
		  end
        end
		FSM_SETUP:
		  // SETUP to ACTIVE
//		  if(tr.HREADY_OUT == 0 && exp_apb_tr.sel == 1)begin
          begin
          exp_ahb_tr.HREADY_OUT = 0;
//          if(tr.HREADY_OUT == 0)begin
//		      `uvm_warning("SETUP", "Entered SETUP State") 
		      exp_apb_tr.sel = 1;
		      exp_apb_tr.enable = 1;
		      exp_ahb_tr.HRESP = 0;
		      exp_apb_tr.wdata = tr.HWDATA;
		      
//		      apb_expected_out.write(exp_apb_tr);
//		      ahb_expected_out.write(exp_ahb_tr);
		      
		      current_state = FSM_ACTIVE;
		      
//		      ral_model.STATUS.BUSY.predict(1'b1);
//              ral_model.STATUS.READY.predict(1'b0);
              if(ral_model.STATUS.BUSY.predict(1'b1) & ral_model.STATUS.READY.predict(1'b0))
                 check_status_register();
              check_ctrl_register();
              check_error_addr_register();
              check_error_info_register();
		      
		  end

		FSM_ACTIVE: begin
		   //regular completion cycle
//		   `uvm_warning("ACTIVE", "Entered ACTIVE State")
		   exp_apb_tr.sel = 1;
		   exp_ahb_tr.HREADY_OUT = 1;
		   beat = beat + 1;
		   
		   if(tr.HWRITE == 0)
		      exp_apb_tr.rdata = tr.HRDATA;
		   
		   exp_ahb_tr.HRESP = 0;
		   
		   apb_expected_out.write(exp_apb_tr);
		   ahb_expected_out.write(exp_ahb_tr);
		   
		   current_state = FSM_IDLE;
		   
		   if(ral_model.STATUS.BUSY.predict(1'b0) & ral_model.STATUS.READY.predict(1'b1))
                 check_status_register();
		   check_ctrl_register();
           check_error_addr_register();
           check_error_info_register();
		   
		   
		end
		
		endcase
		end
	
	
	endfunction
	
	

endclass