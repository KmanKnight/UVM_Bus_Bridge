class apb_monitor extends uvm_monitor;

    `uvm_component_utils(apb_monitor)
    
    virtual apb_if vif;
    
    // uvm analysis port
	uvm_analysis_port #(apb_seq_item) ap;
    
    function new(string name = "apb monitor", uvm_component parent = null);
        super.new(name,parent);
        ap = new("ap", this);
    endfunction
	
	// build phase
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db#(virtual apb_if)::get(this,"","apb_vif",vif)) begin
			`uvm_fatal("APB_MONITOR", "Failed to get APB VIF")
		end
	endfunction
    
    // run phase
    task run_phase(uvm_phase phase);
		apb_seq_item tr;
		
		forever begin
			wait_for_transfer_complete();
			
			tr = apb_seq_item::type_id::create("tr");
			capture_pins(tr);
		    
			ap.write(tr);
		end
    endtask
	
	task wait_for_transfer_complete();
		forever begin
			@(vif.monitor_cb);
			
			if ((vif.monitor_cb.PRESETn === 1) && (vif.monitor_cb.PSEL === 1) && (vif.monitor_cb.PENABLE === 1) && (vif.monitor_cb.PREADY === 1)) begin
				return;
			end
		end
	endtask
	
	function void capture_pins(apb_seq_item tr);
		tr.addr = vif.PADDR;
		tr.write = vif.PWRITE;
		tr.wdata = vif.PWDATA;
		tr.rdata = vif.PRDATA;
		tr.slverr = vif.PSLVERR;
		
		// Add these signals to monitor
		tr.sel    = vif.PSEL;
        tr.enable = vif.PENABLE;
        tr.ready = vif.PREADY;
		
	endfunction

endclass
