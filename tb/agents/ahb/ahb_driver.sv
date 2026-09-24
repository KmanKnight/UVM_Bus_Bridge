class ahb_driver extends uvm_driver #(ahb_seq_item);

	`uvm_component_utils(ahb_driver) //Factory
	
	virtual ahb_if vif;
	
	function new(string name = "ahb_driver", uvm_component parent = null);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if (!uvm_config_db#(virtual ahb_if)::get(this, "", "vif", vif))
			`uvm_fatal("AHB_DRIVER", "Failed to get vif from config_db")
	endfunction
	
	task run_phase(uvm_phase phase);
		reset_dut();
		forever begin
			seq_item_port.get_next_item(req);
			drive_transfer(req);
			wait_for_hready();
			req.rdata = vif.HRDATA;
			seq_item_port.item_done();
			vif.transfer_done.trigger;
		end
	endtask
	
	//Resets the DUT
	task reset_dut();
		vif.HRESETn <= 0;
		repeat(3) @(posedge vif.HCLK)
		vif.HRESETn <= 1;
	endtask
	
	//Puts the generated pins from req to the interface
	task drive_transfer(ahb_seq_item item)
		vif.HWRITE 		<= req.HWRITE;
		vif.HSEL 		<= req.HSEL;
		vif.HREADY_IN 	<= req.HREADY_IN;
		vif.HTRANS 		<= req.HTRANS;
		vif.HSIZE 		<= req.HSIZE;
		vif.HBURST 		<= req.HBURST;
		vif.HADDR 		<= req.HADDR;
		vif.HWDATA 		<= req.HWDATA;
	endtask
	
	//Waits for HREADY to continue testing
	function wait_for_hready()
		while (!vif.HREADY_OUT);
	endfunction

endclass