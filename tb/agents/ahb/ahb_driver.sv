class ahb_driver extends uvm_driver #(ahb_seq_item);

	`uvm_component_utils(ahb_driver) //Factory
	
	virtual ahb_if vif;
	uvm_event T_DONE;
	bit multi_trans;
	bit no_interrupt;
	
	function new(string name = "ahb_driver", uvm_component parent = null);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if (!uvm_config_db#(virtual ahb_if)::get(this, "", "ahb_vif", vif))
			`uvm_fatal("AHB_DRIVER", "Failed to get vif from config_db")
	endfunction
	
	task run_phase(uvm_phase phase);
	    T_DONE = uvm_event_pool::get_global("T_DONE");
		reset_dut();
		forever begin
		  @(posedge vif.HCLK);
		  if (vif.HREADY_OUT && !vif.HRESP) begin
		  seq_item_port.try_next_item(req);
		  	if (req) begin
		  	    multi_trans = req.multi_trans;
		  	    no_interrupt = req.no_interrupt;
				
				fork
				    begin : drive_thread
				        drive_transfer(req);
				        if (req.is_soft_reset_mid_transfer) soft_reset_mid_transfer();
				        if (req.is_mid_reset) mid_reset();
				        wait_for_hready();
				        req.HRDATA = vif.HRDATA;
				        
				    end
				    begin : HRESP_checker_thread
				        wait (vif.HRESP);
				        req.HRESP = 1;
				    end
				join_any
				disable fork;
				
				seq_item_port.item_done();
				T_DONE.trigger();
			end
	      end else if(vif.HREADY_OUT && vif.HRESP && !no_interrupt) begin
                        clear_stickys();
                        repeat(1) @(posedge vif.HCLK);
                   end
	      else if(!multi_trans || vif.HRESP) drive_idle();
	   end
	endtask
	
	//Resets the DUT
	task reset_dut();
		vif.HRESETn <= 0;
		repeat(3) @(posedge vif.HCLK);
		vif.HRESETn <= 1;
	endtask
	
	//Puts the generated pins from req to the interface
	task drive_transfer(ahb_seq_item req);
		vif.HWRITE 		<= req.HWRITE;
		vif.HRESETn     <= req.HRESETn;
		vif.HSEL 		<= 1;
		vif.HREADY_IN 	<= 1;
		vif.HTRANS 		<= req.HTRANS;
		vif.HSIZE 		<= req.HSIZE;
		vif.HBURST 		<= req.HBURST;
		vif.HADDR 		<= req.HADDR;
		vif.HWDATA 		<= req.HWDATA;
		vif.CURRENT_TEST<= req.CURRENT_TEST;
	endtask
	
	task drive_idle();
		vif.HWRITE 		<= 1;
		vif.HRESETn     <= 1;
		vif.HSEL 		<= 1;
		vif.HREADY_IN 	<= 1;
		vif.HTRANS 		<= 2'b00; //IDLE
		vif.HSIZE 		<= 3'b010;
		vif.HBURST 		<= 3'b000;
		vif.HADDR 		<= 8'h00000000;
		vif.HWDATA 		<= 8'h00000000;
		//vif.CURRENT_TEST<= 6'b111111;
	endtask
	
	task clear_stickys();
	   vif.HWRITE 		<= 1;
		vif.HRESETn     <= 1;
		vif.HSEL 		<= 1;
		vif.HREADY_IN 	<= 1;
		vif.HTRANS 		<= 2'b10; //IDLE
		vif.HSIZE 		<= 3'b010;
		vif.HBURST 		<= 3'b000;
		vif.HADDR 		<= 32'h00000F04;
		vif.HWDATA 		<= 32'h000000F0;
		vif.CURRENT_TEST<= 6'b111110;
	endtask
	
	task mid_reset();
		repeat(1) @(posedge vif.HCLK);
		vif.HRESETn <= 0;
	endtask
	
	// LS start
	task soft_reset_mid_transfer();
		repeat(2) @(posedge vif.HCLK);
		@(negedge vif.HCLK);
		
		vif.HADDR <= 32'h0000_0F00; // CTRL REGISTER ADDRESS
		vif.HWDATA <= 32'h0000_0073; // SET CTRL SOFT RESET BIT TO 1
		vif.HWRITE <= 1; 
		vif.HTRANS <= 2'b10;
		vif.HSEL <= 1;
		vif.HREADY_IN <= 1;
		
		@(posedge vif.HCLK);
		drive_idle();
	endtask
	// LS end
	
	//Waits for HREADY to continue testing
	task wait_for_hready();
		forever begin
		  @(posedge vif.HCLK)
		  if (vif.HREADY_OUT) break;
		end
	endtask

endclass