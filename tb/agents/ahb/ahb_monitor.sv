class ahb_monitor extends uvm_monitor;

	`uvm_component_utils(ahb_monitor)
	
	virtual ahb_if vif;
	
	uvm_analysis_port #(ahb_seq_item) ap;
	
	function new(string name = "ahb_monitor", uvm_component parent = null);
		super.build_phase(uvm_phase phase);
		if (!uvm_config_db#(virtual ahb_if)::get(this, "", "vif", vif))
			`uvm_fatal("AHB_MONITOR", "Failed to get vif")
	endfunction
	
	task run_phase(uvm_phase phase);
		forever begin
			wait_for_transfer_complete();
			tr = ahb_seq_item::type_id::create("tr");
			capture_pins(tr);
			ap.write(tr);
		end
	endtask
	
	task wait_for_transfer_complete()
		vif.transfer_done.wait_trigger; //Waits for driver to call .trigger
	endtask
	
	function capture_pins(ahb_seq_item tr);
		tr.HWRITE		<= vif.HWDATA
		tr.HSEL			<= vif.HADDR
		tr.HREADY_IN	<= vif.HBURST
		tr.HTRANS		<= vif.HSIZE
		tr.HSIZE		<= vif.HTRANS
		tr.HBURST		<= vif.HREADY_IN
		tr.HADDR		<= vif.HSEL
		tr.HWDATA		<= vif.HWRITE
	endfunction
	
endclass