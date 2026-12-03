class ahb_monitor extends uvm_monitor;

	`uvm_component_utils(ahb_monitor)
	
	virtual ahb_if vif;
	uvm_event T_DONE;
	
	uvm_analysis_port #(ahb_seq_item) ap;
	
	function new(string name = "ahb_monitor", uvm_component parent = null);
		super.new(name, parent);
		ap = new("ap", this);
	endfunction
	
	function void build_phase(uvm_phase phase);
	   super.build_phase(phase);
	   if (!uvm_config_db#(virtual ahb_if)::get(this, "", "ahb_vif", vif))
			`uvm_fatal("AHB_MONITOR", "Failed to get vif")
    endfunction
	
	task run_phase(uvm_phase phase);
	ahb_seq_item tr;
		forever begin
			@(vif.monitor_cb);
//			wait_for_transfer_complete();
			tr = ahb_seq_item::type_id::create("tr");
			capture_pins(tr);
            
			ap.write(tr);
		end
	endtask

	task wait_for_transfer_complete();
	    T_DONE = uvm_event_pool::get_global("T_DONE");
		T_DONE.wait_trigger; //Waits for driver to call .trigger
	endtask
	
	function capture_pins(ahb_seq_item tr);
//		tr.HRESETn		= vif.HRESETn;
//		tr.HWRITE		= vif.HWRITE;
//		tr.HTRANS		= vif.HTRANS;
//		tr.HSIZE		= vif.HSIZE;
//		tr.HBURST		= vif.HBURST;
//		tr.HADDR		= vif.HADDR;
//		tr.HWDATA		= vif.HWDATA;
//		tr.HRESP 		= vif.HRESP;
//		tr.HRDATA		= vif.HRDATA;
		
//		// add these signals
//		tr.HSEL       = vif.HSEL;
//        tr.HREADY_IN  = vif.HREADY_IN;
//        tr.HREADY_OUT = vif.HREADY_OUT;

        tr.HRESETn   = vif.monitor_cb.HRESETn;
        tr.HWRITE    = vif.monitor_cb.HWRITE;
        tr.HTRANS    = vif.monitor_cb.HTRANS;
        tr.HSIZE     = vif.monitor_cb.HSIZE;
        tr.HBURST    = vif.monitor_cb.HBURST;
        tr.HADDR     = vif.monitor_cb.HADDR;
        tr.HWDATA    = vif.monitor_cb.HWDATA;
        tr.HRESP     = vif.monitor_cb.HRESP;
        tr.HRDATA    = vif.monitor_cb.HRDATA;
        tr.HSEL      = vif.monitor_cb.HSEL;
        tr.HREADY_IN = vif.monitor_cb.HREADY_IN;
        tr.HREADY_OUT = vif.monitor_cb.HREADY_OUT;
		
	endfunction
	
endclass