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
// Revision: 1.12 Addtional edits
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
     FSM_ACTIVE//,
//     FSM_COMPLETE
    } fsm_state;
    
    fsm_state current_state;
    
    virtual function void write_apb(apb_seq_item tr);
    
        `uvm_info("BUILD_CHECK_2026",
        "UPDATED REFERENCE MODEL IS EXECUTING",
        UVM_NONE)
    
        if (tr == null)
            `uvm_fatal("NULL_APB", "Received null APB transaction")

        if (!(tr.sel && tr.enable && tr.ready))
            return;
    
        stored_apb = apb_seq_item::type_id::create("stored_apb");
        stored_apb.copy(tr);

    endfunction
    
    virtual function void write_ahb(ahb_seq_item tr);
    
//    if(tr.HTRANS == HTRANS_IDLE || tr.HTRANS == HTRANS_IDLE_2 || tr.HTRANS == HTRANS_NONSEQ)
//        beat = 4'b0;
    if (current_state == FSM_IDLE &&
        tr.HSEL &&
        tr.HREADY_IN &&
        tr.HREADY_OUT &&
        tr.HTRANS == HTRANS_NONSEQ)
        beat = 5'd0;
    
    if (!tr.HRESETn)begin
        predict_reset(tr);
        ral_model.CTRL.reset();
        soft_reset = 0;
        return;
    end
    
    if (soft_reset)begin
//        ral_model.CTRL.predict(1'b1);
        predict_reset(tr);
        soft_reset = 0;
        return;
    end
    
    timeout_decode = 4 * (reg_vif.CTRL[6:4] + 1);
    
     //Target side error observed
    if( stored_apb != null)begin
        if ( stored_apb.slverr )begin
            if(exp_apb == null)
                exp_apb = apb_seq_item::type_id::create("exp_apb");
            exp_apb.slverr = 1;
//            exp_apb.addr = tr.HADDR;
        end
    end    

    
    process_ahb_request(tr);
    
    endfunction
    
    function void predict_reset(ahb_seq_item tr); begin
    
        `uvm_info("ERROR_TRACE",
        $sformatf(
            "RESET PREDICTED | time=%0t "
            "HRESETn=%b soft_reset=%b "
            "old_expected_addr=%h actual_addr=%h",
            $time, tr.HRESETn, soft_reset,
            ral_model.ERROR_ADDR.get_mirrored_value(),
            reg_vif.ERROR_ADDR
        ),
        UVM_NONE)
    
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
		
//		apb_expected_out.write(exp_apb);
//        ahb_expected_out.write(exp_ahb);
		
    end
    endfunction
    
    function void process_ahb_request(ahb_seq_item tr);
    
		case(current_state)
        FSM_IDLE: begin
        
            if(tr.HSEL && tr.HREADY_IN && (tr.HTRANS == HTRANS_NONSEQ || tr.HTRANS == HTRANS_SEQ) )begin
                  
                   //beat overflow handling 
                  if(beat >= 5'd16 && tr.HTRANS == HTRANS_SEQ)begin
                    `uvm_info("BEAT_OVERFLOW",
                            $sformatf("Overflow detected: beat=%0d addr=%h",
                                      beat, tr.HADDR),
                            UVM_LOW)
                    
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
//                      if(exp_ahb == null)
//                            exp_ahb = ahb_seq_item::type_id::create("exp_ahb");
//                      if(exp_apb == null)
//                            exp_apb = apb_seq_item::type_id::create("exp_apb");
		              
		              exp_apb.addr = tr.HADDR;
                      exp_apb.write = tr.HWRITE;
                      
//                      if(exp_apb.write)begin
        //              if(tr.HWRITE)begin
                        exp_apb.wdata = tr.HWDATA;
//                        `uvm_info("ENTERED HWRITE", $sformatf("expected wdata:%h actual wdata:%h",exp_apb.wdata, tr.HWDATA), UVM_LOW)
//                      end
		              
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
                  
                      
//                  

                  
            end
            else begin
                 
                 if(tr.HADDR > 32'hFFF)begin
                      process_addr_err(tr); 
//                      `uvm_info("ENTERED ADDR_ERROR PROCESSING", $sformatf("expected addr:%h",tr.HADDR), UVM_LOW)
                  end
            
                 if(exp_ahb != null)
                    exp_ahb.HREADY_OUT = 1;

                 if(exp_apb != null)
                    exp_apb.sel = 0;
                    
//                 ral_model.STATUS.READY.predict(1'b1);
//                 ral_model.STATUS.BUSY.predict(1'b0);
                   void'(ral_model.STATUS.READY.predict(1'b1));
                   void'(ral_model.STATUS.BUSY.predict(1'b0));
            end
            
        end
        FSM_SETUP:begin
        
//            if(exp_apb.write)begin
////              if(tr.HWRITE)begin
//                exp_apb.wdata = tr.HWDATA;
//                `uvm_info("ENTERED HWRITE", $sformatf("expected wdata:%h actual wdata:%h",exp_apb.wdata, tr.HWDATA), UVM_LOW)
//              end
//            exp_apb.addr = tr.HADDR;
//            exp_apb.write = tr.HWRITE;
            exp_apb.enable = 0;
            
            void'(ral_model.STATUS.READY.predict(1'b0));
            void'(ral_model.STATUS.BUSY.predict(1'b1));
            
            current_state = FSM_ACTIVE;
        end
        FSM_ACTIVE:begin
//            if(!(beat == expected_beats))begin
            
            exp_apb.enable = 1;
            exp_apb.sel = 1;
        
            if(stored_apb != null)begin
                if(stored_apb.ready)begin
                    
                    // deassert pslverr
                    exp_apb.slverr = 0;
//                    ral_model.STATUS.READY.predict(1'b1);
//                    ral_model.STATUS.BUSY.predict(1'b0);
//                      void'(ral_model.STATUS.READY.predict(1'b0));
//                      void'(ral_model.STATUS.BUSY.predict(1'b1));
                    // target error handling
                    if(stored_apb.slverr)begin
                        exp_ahb.HRESP = stored_apb.slverr;
                        
                        void'(ral_model.ERROR_ADDR.predict(/*tr.HADDR*/ exp_apb.addr));
                        void'(ral_model.ERROR_INFO.CLASS.predict(2'b11));
                        void'(ral_model.ERROR_INFO.DIR.predict(/*tr.HWRITE*/ exp_apb.write));
                        void'(ral_model.ERROR_INFO.BEAT.predict(beat[2:0]));
                        void'(ral_model.STATUS.PSLVERR.predict(1'b1));
                        
                        
                        
                    end
                    if(exp_ahb.HADDR < 32'hF00 && !exp_apb.write)
                        exp_ahb.HRDATA = stored_apb.rdata;
                    else
                        exp_ahb.HRDATA = 0;
                    
                    if(beat < 5'd16)
                        beat = beat + 1'b1;
                     
                    exp_ahb.HREADY_OUT = 1;
                    exp_apb.sel = 1;
                    exp_apb.ready = 1;
                    
                    current_state = FSM_IDLE;
                    
                    if(tr.HRESETn)begin 
                        void'(ral_model.STATUS.READY.predict(1'b1));
                        void'(ral_model.STATUS.BUSY.predict(1'b0));
                        
//                        check_status_register();
                    end
                        
                    check_ctrl_register();
//                    if(ral_model.STATUS.BUSY.predict(1'b1))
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
//                    `uvm_info("ENTERED TIMEOUT HANDLING", $sformatf("timeout_val:%b addr:%b", timeout_decode, cycle), UVM_LOW)
                        exp_ahb.HREADY_OUT = 1;
                        exp_ahb.HRESP = 1;
                        exp_apb.sel = 0;
                        exp_apb.ready = 0;
                        
                        ral_model.ERROR_ADDR.predict(/*tr.HADDR*/exp_apb.addr);
                        ral_model.ERROR_INFO.CLASS.predict(2'b10);
                        ral_model.ERROR_INFO.DIR.predict(/*tr.HWRITE*/exp_apb.write);
                        ral_model.ERROR_INFO.BEAT.predict(beat[2:0]);
                        ral_model.STATUS.TIMEOUT_ERR.predict(1'b1);
                        
                        current_state = FSM_IDLE;
                        
//                        ral_model.STATUS.READY.predict(1'b1);
//                        ral_model.STATUS.BUSY.predict(1'b0);
                        if(tr.HRESETn)begin
                            void'(ral_model.STATUS.READY.predict(1'b1));
                            void'(ral_model.STATUS.BUSY.predict(1'b0));
                            
//                            if(ral_model.STATUS.BUSY.predict(1'b1))
//                                check_status_register();
                        end
                        
                        
                        check_ctrl_register();
                        check_status_register();
                        check_error_addr_register();
                        check_error_info_register();
                        
                        apb_expected_out.write(exp_apb);
                        ahb_expected_out.write(exp_ahb);
                        
                        stored_apb = null;
                        
                    end
                    else begin
//                        void'(ral_model.STATUS.READY.predict(1'b0));
//                        void'(ral_model.STATUS.BUSY.predict(1'b1));
                    end
                    if(reg_vif.CTRL[7])
                        cycle = cycle + 1;
                end
            end
            
            
//                current_state = FSM_COMPLETE;       
            
//            `uvm_info("Read Data", $sformatf("expected data:%h addr:%h", exp_ahb.HRDATA, tr.HADDR), UVM_LOW)
                
            
                
//            current_state = FSM_IDLE;   
                
//        end
//        FSM_COMPLETE:begin
        
//            apb_expected_out.write(exp_apb);
//            ahb_expected_out.write(exp_ahb);
            
//            current_state = FSM_IDLE;        

//        end
        
        endcase
		  
    endfunction
    
    function void process_register_access(ahb_seq_item tr);begin

        if(exp_ahb == null)
            exp_ahb = ahb_seq_item::type_id::create("exp_ahb");
        if(exp_apb == null)
            exp_apb = apb_seq_item::type_id::create("exp_apb");
		
//        `uvm_info("ENTERED REGISTER ACCESS", $sformatf("expected data:%h addr:%h", exp_ahb.HRDATA, tr.HADDR), UVM_LOW)
        
        exp_apb.addr = tr.HADDR;
        exp_apb.write = tr.HWRITE;
    
        if((tr.HADDR >= 32'hF00 && tr.HADDR <= 32'hF0C)) begin
		  
     	      // CTRL Register access
		      if(tr.HADDR == 32'hF00)begin
		          if (!tr.HWRITE)
                      exp_ahb.HRDATA = ral_model.CTRL.get_mirrored_value();
		          else if (tr.HWRITE)begin		          
                      void'(ral_model.CTRL.predict((tr.HWDATA & 32'hF9), -1, UVM_PREDICT_WRITE));
                      if(tr.HWDATA[1])
                        soft_reset = 1;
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
		 
//		 `uvm_info("LEAVING REGISTER ACCESS", $sformatf("expected data:%h addr:%h", exp_ahb.HRDATA, tr.HADDR), UVM_LOW)
		 
//         apb_expected_out.write(exp_apb);
//         ahb_expected_out.write(exp_ahb);
		 
    end
    
    endfunction
    
    function void process_addr_err(ahb_seq_item tr);
    
        `uvm_info("ERROR_TRACE",
        $sformatf(
            "PREDICT ADDR ERROR | time=%0t addr=%h "
            "HTRANS=%b beat=%0d state=%s",
            $time, tr.HADDR, tr.HTRANS,
            beat, current_state.name()
        ),
        UVM_NONE)
    
        if(exp_ahb == null)
            exp_ahb = ahb_seq_item::type_id::create("exp_ahb");
        if(exp_apb == null)
            exp_apb = apb_seq_item::type_id::create("exp_apb");
        
        exp_apb.addr = tr.HADDR;
        exp_apb.write = tr.HWRITE;
        
        ral_model.ERROR_ADDR.predict(/*tr.HADDR*/ exp_apb.addr);
        ral_model.ERROR_INFO.CLASS.predict(2'b01);
        ral_model.ERROR_INFO.DIR.predict(/*tr.HWRITE*/ exp_apb.write);
        ral_model.ERROR_INFO.BEAT.predict(beat[2:0]);
        ral_model.STATUS.ADDR_ERR.predict(1'b1);
        
        
        
        exp_ahb.HRESP = 1;
        exp_ahb.HREADY_OUT = 1;
        exp_apb.sel = 0;
        
        if(tr.HRESETn)begin
            void'(ral_model.STATUS.READY.predict(1'b1));
            void'(ral_model.STATUS.BUSY.predict(1'b0));
            
//            if(ral_model.STATUS.BUSY.predict(1'b1))
//                check_status_register();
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
        
//        `uvm_info("ENTERED STATUS CHECK", $sformatf("expected data:%h actual:%h", ral_model.STATUS.get_mirrored_value(),reg_vif.STATUS), UVM_LOW)
        
        expected = ral_model.STATUS.get_mirrored_value();
        actual = reg_vif.STATUS;
//        if(tr.HRESETn)begin
        if (actual != expected[31:0]) begin
         `uvm_error("STATUS_CHECK_2.0",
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
//         end
         
    endfunction


	///////////////////////////////////////////////////////////////////////////
	// ERROR_ADDR REGISTER COMPARE
	///////////////////////////////////////////////////////////////////////////    

   function void check_error_addr_register();
        logic [31:0] expected;
        logic [31:0] actual;
        
        
        
//        `uvm_info("ENTERED ERROR ADDR CHECK", $sformatf("expected data:%h actual:%h", ral_model.ERROR_ADDR.get_mirrored_value(),reg_vif.ERROR_ADDR), UVM_LOW)
        
        expected = ral_model.ERROR_ADDR.get_mirrored_value();
        actual = reg_vif.ERROR_ADDR;
        
//        if (actual != expected[31:0]) begin
//        `uvm_error("ERROR_ADDR CHECK",
//            $sformatf(
//                "ERROR_ADDR mismatch: expected=%h actual=%h",
//                expected,
//                actual
//             ))
//         end
           if (actual !== expected) begin
                `uvm_info("ERROR_TRACE",
                    $sformatf(
                        "ADDR MISMATCH | time=%0t "
                        "expected=%h actual=%h "
                        "state=%s beat=%0d",
                        $time, expected, actual,
                        current_state.name(), beat
                    ),
                    UVM_NONE)
            end
    endfunction

	///////////////////////////////////////////////////////////////////////////
	// ERROR_INFO REGISTER COMPARE
	///////////////////////////////////////////////////////////////////////////  
    
   function void check_error_info_register();
        logic [31:0] expected;
        logic [31:0] actual;
        
//        `uvm_info("ENTERED ERROR INFO CHECK", $sformatf("expected data:%h actual:%h", ral_model.ERROR_INFO.get_mirrored_value(),reg_vif.ERROR_INFO), UVM_LOW)
        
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
