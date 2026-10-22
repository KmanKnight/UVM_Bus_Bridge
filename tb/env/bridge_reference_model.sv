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

    apb_seq_item exp_apb_tr;
    ahb_seq_item exp_ahb_tr;
//    ral_model ralmodel;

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
    
    logic [1:0] dummy_state;
    

    fsm_state current_state;


	virtual function void write(ahb_seq_item tr);
			  
//			`uvm_info("HRESETn value", $sformatf("HRESETn: %0d", tr.HRESETn), UVM_LOW)
//            `uvm_info("REF_MODEL_INPUT",
//                $sformatf(
//                    "Received: ADDR=%h WRITE=%b DATA=%h TRANS=%b SEL=%b READY_IN=%b READY_OUT=%b RESETn=%b STATE=%b",
//                    tr.HADDR,
//                    tr.HWRITE,
//                    tr.HWDATA,
//                    tr.HTRANS,
//                    tr.HSEL,
//                    tr.HREADY_IN,
//                    tr.HREADY_OUT,
//                    tr.HRESETn,
//                    current_state
//                ),
//             UVM_LOW)
		// Hard reset Behavior
		if(!tr.HRESETn) begin
          
//          `uvm_warning("HRESETn set", "Entered the reset")
          
          exp_apb_tr = apb_seq_item::type_id::create("exp_apb_tr");
		  exp_ahb_tr = ahb_seq_item::type_id::create("exp_ahb_tr");  
            
		  exp_apb_tr.sel = 0;
		  exp_apb_tr.enable = 0;
		  exp_apb_tr.addr = 0;
		  exp_apb_tr.wdata = 0;
		  exp_apb_tr.rdata = 0;
//		  exp_apb_
		  exp_ahb_tr.HREADY_OUT = 0;
		  exp_ahb_tr.HRESP = 0;
		  exp_ahb_tr.HRDATA = 0;
		  exp_ahb_tr.HTRANS = HTRANS_IDLE;
		  current_state = FSM_IDLE;
		  
////		  if(ralmodel.ctrl.get_mirrored_value() != 32'h71)
////		      `uvm_error("CTRL_STATUS", "Reset behavior is invalid")
////		  if(ralmodel.status.get_mirrored_value() != 32'h1)
////		      `uvm_error("RESET_STATUS", "Reset behavior is invalid")
////		  if(ralmodel.err_addr.get_mirrored_value() != 32'h0)
////		      `uvm_error("RESET_ERR_ADDR", "Reset behavior is invalid")
////		  if(ralmodel.err_info.get_mirrored_value() != 32'h0)
////		      `uvm_error("RESET_ERR_INFO", "Reset behavior is invalid")
          
//          apb_expected_out.write(exp_apb_tr);
//		  ahb_expected_out.write(exp_ahb_tr);
          
		end
		
//		 Soft Reset
//		else if(ralmodel.ctrl.soft_rst.get_mirrored_value())begin
		
//              exp_apb_tr.sel = 0;
//              exp_apb_tr.enable = 0;
//              exp_apb_tr.addr = 0;
//              exp_apb_tr.wdata = 0;
//              exp_ahb_tr.HREADY_OUT = 1;
//              exp_ahb_tr.HRESP = 0;
//              exp_ahb_tr.HRDATA = 0;
//              exp_ahb_tr.HTRANS = HTRANS_IDLE;
//              current_state = FSM_IDLE;
              
//              if(ralmodel.ctrl.get_mirrored_value() != 32'h71)
//                  `uvm_error("CTRL_STATUS", "Reset behavior is invalid")
//              if(ralmodel.status.get_mirrored_value() != 32'h1)
//                  `uvm_error("RESET_STATUS", "Reset behavior is invalid")
//              if(ralmodel.err_addr.get_mirrored_value() != 32'h0)
//                  `uvm_error("RESET_ERR_ADDR", "Reset behavior is invalid")
//              if(ralmodel.err_info.get_mirrored_value() != 32'h0)
//                  `uvm_error("RESET_ERR_INFO", "Reset behavior is invalid")
//		end
		
//        begin
		else begin
		case (current_state)
		FSM_IDLE:
		//IDLE 
		
//		begin 
//		    exp_apb_tr = apb_seq_item::type_id::create("exp_apb_tr");
//		    exp_ahb_tr = ahb_seq_item::type_id::create("exp_ahb_tr"); 
//		    exp_apb_tr.addr = tr.HADDR;
//		end
		
		if(tr.HSEL && tr.HREADY_IN && (tr.HTRANS == HTRANS_NONSEQ || tr.HTRANS == HTRANS_SEQ))begin
            
//          `uvm_warning("IDLE", "Entered IDLE State")  
          exp_apb_tr = apb_seq_item::type_id::create("exp_apb_tr");
		  exp_ahb_tr = ahb_seq_item::type_id::create("exp_ahb_tr"); 
		  exp_apb_tr.addr = tr.HADDR;
		  
          //IDLE to SETUP
		  if((tr.HADDR > 32'hF0C && tr.HADDR <= 32'hFFF && tr.HREADY_OUT) || tr.HADDR < 32'hF00)begin
//		      if(ralmodel.ctrl.en.get_mirrored_value() == 1'b1)begin // RAL MODEL
		      
              //exp_apb_tr.addr = tr.HADDR;
              exp_apb_tr.sel = 0;
              exp_ahb_tr.HREADY_OUT =0;
              exp_apb_tr.write = tr.HWRITE;
              exp_apb_tr.slverr = 0;
              exp_apb_tr.enable = 0;
              
		      
		      //end
//		      apb_expected_out.write(exp_apb_tr);
//		      ahb_expected_out.write(exp_ahb_tr);
		      
		      current_state = FSM_SETUP;

		      
		  end 
		  // for register access
		  else if(tr.HADDR >= 32'hF00 && tr.HADDR <= 32'hF0C) begin
		  
//              exp_apb_tr = apb_seq_item::type_id::create("exp_apb_tr");
//		      exp_ahb_tr = ahb_seq_item::type_id::create("exp_ahb_tr");  
		  
//		      // CTRL Register access
		      if(tr.HADDR == 32'hF00)begin
		          if (!tr.HWRITE)begin
//		              if(ralmodel.ctrl.get_mirrored_value() != tr.HRDATA)
//		                 `uvm_error("CTRL_ACCESS", "Data read does not match the register value.") 
                      exp_apb_tr.rdata = tr.HRDATA;
		          end
//		          else if (tr.HWRITE)begin
//		              if((ralmodel.ctrl.get_mirrored_value() & 32'hFFFF_FF04) != ralmodel.ctrl.get_mirrored_value())
//		                  `uvm_error("CTRL_INVALID_WRITE", "Write is illegal on reserved bits.")
//		              else if(ralmodel.ctrl.get_mirrored_value() != tr.HWDATA)
//		                  `uvm_error("CTRL_WRITE", "Data write is not equal to register value.") 
//		          end
		      end
//		      // STATUS Register access
		      if(tr.HADDR == 32'hF04)begin
		          if (!tr.HWRITE)begin
//		              if(ralmodel.status.get_mirrored_value() != tr.HRDATA)
//		                 `uvm_error("STATUS_ACCESS", "Data read does not match the register value.") 
		                  exp_apb_tr.rdata = tr.HRDATA;
		          end
//		          else if (tr.HWRITE)begin
//		              if((ralmodel.status.get_mirrored_value() & 32'hFFFF_FF0F) != ralmodel.ctrl.get_mirrored_value())
//		                  `uvm_error("STATUS_INVALID_WRITE", "Write is illegal on reserved bits.")
//		              else if((ralmodel.status.get_mirrored_value() & tr.HWDATA) == 32'h0)
//		                  `uvm_error("STATUS_W1C", "Data write did not clear as intended.") 
//		          end
		      end
		      
//		      // ERROR_ADDRESS Register access
		      if(tr.HADDR == 32'hF08)begin
		          if (!tr.HWRITE)begin
//		              if(ralmodel.err_addr.get_mirrored_value() != tr.HRDATA)
//		                 `uvm_error("ERROR_ADDR_ACCESS", "Data read does not match the register value.") 
                         exp_apb_tr.rdata = tr.HRDATA;
		          end
//		          else if (tr.HWRITE)begin
//		              if(ralmodel.err_addr.get_mirrored_value() == tr.HWDATA)begin
//		                  `uvm_warning("ERR_ADDR_WRITE", "Write matches the register value either by conicedance or mistake")
//		                  exp_ahb_tr.HRESP = 0;
//		              end
//		          end
		      end
		      
//		      // ERROR_INFO Register access
		      if(tr.HADDR == 32'hF0C)begin
		          if (!tr.HWRITE)begin
//		              if(ralmodel.err_info.get_mirrored_value() != tr.HRDATA)
//		                 `uvm_error("ERROR_INFO_ACCESS", "Data read does not match the register value.") 
                         exp_apb_tr.rdata = tr.HRDATA;
		          end
//		          else if (tr.HWRITE)begin
//		              if(ralmodel.err_info.get_mirrored_value() == tr.HWDATA)begin
//		                  `uvm_warning("ERR_INFO_WRITE", "Write matches the register value either by conicedance or mistake")
//		                      exp_ahb_tr.HRESP = 0;
//		                  end
//		          end
		      end
		      
		      current_state = FSM_IDLE;
		  end
		  // outside of range --> address error handling
		  else if(tr.HADDR > 32'hF0C)begin
		      
//		      exp_apb_tr = apb_seq_item::type_id::create("exp_apb_tr");
//		      exp_ahb_tr = ahb_seq_item::type_id::create("exp_ahb_tr");  
		      
//		      if(ralmodel.err_info._class.get_mirrored_value() != 2'b01)
//		          `uvm_error("INFO_ADDR_ERR_FLAG", "Address error was not recorded")
//		      if((ralmodel.ctrl.err_int_en.get_mirrored_value() == 1) && !(ralmodel.ctrl.err_int.get_mirrored_value()) )
//		          `uvm_error("ERR_INT_FLAG", "Address error was not recorded")
//		      if(ralmodel.status.addr_err.get_mirrored_value() != 1)
//		          `uvm_error("STATUS_ADDR_ERR_FLAG", "Address error was not recorded")
		          
		      exp_apb_tr.sel = 0;
		      exp_ahb_tr.HREADY_OUT = 1;
		      exp_ahb_tr.HRESP = 1;
		      exp_ahb_tr.HTRANS = HTRANS_IDLE;
		      
		      current_state = FSM_IDLE;
		      
		  end
		  
		  // any other combination (Table CL-2) to IDLE
		  else if((tr.HTRANS == HTRANS_IDLE) || (tr.HTRANS == HTRANS_IDLE_2)) begin
		  
		      exp_apb_tr.sel = 0;
		      exp_ahb_tr.HREADY_OUT = 1;
		      
		      apb_expected_out.write(exp_apb_tr);
		      ahb_expected_out.write(exp_ahb_tr);
		      
		      current_state = FSM_IDLE;
		  
		  end
	    end
		FSM_SETUP:
		  // SETUP to ACTIVE
//		  if(tr.HREADY_OUT == 0 && exp_apb_tr.sel == 1)begin
          if(tr.HREADY_OUT == 0)begin
//		      `uvm_warning("SETUP", "Entered SETUP State") 
		      exp_apb_tr.sel = 1;
		      exp_apb_tr.enable = 1;
		      
		      exp_apb_tr.wdata = tr.HWDATA;
		      
//		      apb_expected_out.write(exp_apb_tr);
//		      ahb_expected_out.write(exp_ahb_tr);
		      
		      current_state = FSM_ACTIVE;
		  end

		FSM_ACTIVE: begin
		   //regular completion cycle
//		   `uvm_warning("ACTIVE", "Entered ACTIVE State")
		   exp_apb_tr.sel = 1;
		   exp_ahb_tr.HREADY_OUT = 1;
		   
		   if(tr.HWRITE == 0)
		      exp_apb_tr.rdata = tr.HRDATA;
		   
		   exp_ahb_tr.HRESP = exp_apb_tr.slverr;
		   
		   apb_expected_out.write(exp_apb_tr);
		   ahb_expected_out.write(exp_ahb_tr);
		   
		   current_state = FSM_IDLE;
		   
		end
		
		endcase
		end
	
	
	endfunction

endclass