class apb_monitor extends uvm_monitor;

    `uvm_component_utils(apb_monitor)
    
    virtual apb_if vif;
    
    // uvm analysis port
	uvm_analysis_port #(apb_seq_item) ap;
    
    function new(string name = "apb_monitor", uvm_component parent = null);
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
		int observed_waits;
		
		forever begin
			wait_for_transfer_complete(observed_waits);
			
			tr = apb_seq_item::type_id::create("tr");
			capture_pins(tr);
			tr.wait_states = observed_waits;
		
//			`uvm_info("APB_MONITOR", $sformatf("write=%0b addr=%08h wdata=%08h rdata=%08h slverr=%0b waits=%0d", 
//			tr.write, tr.addr, tr.wdata, tr.rdata, tr.slverr, tr.wait_states), UVM_LOW)
			
			ap.write(tr);
		end
    endtask
	
	task wait_for_transfer_complete(output int observed_waits);
		observed_waits = 0;
		
		forever begin
			@(vif.monitor_cb);
			
			if (vif.monitor_cb.PRESETn !== 1'b1 || vif.monitor_cb.PSEL !== 1'b1) begin
				observed_waits = 0;
			end
			
			else if (vif.monitor_cb.PENABLE === 1'b0) begin
				observed_waits = 0;
			end
			
			else if (vif.monitor_cb.PENABLE === 1'b1) begin
				if (vif.monitor_cb.PREADY === 1'b0)
					observed_waits++;
				else if (vif.monitor_cb.PREADY === 1'b1)
					return;
			end
		end
	endtask
	
	function void capture_pins(apb_seq_item tr);
		tr.addr = vif.monitor_cb.PADDR;
		tr.write = vif.monitor_cb.PWRITE;
		tr.wdata = vif.monitor_cb.PWDATA;
		tr.rdata = vif.monitor_cb.PRDATA;
		tr.slverr = vif.monitor_cb.PSLVERR;
	endfunction

endclass
