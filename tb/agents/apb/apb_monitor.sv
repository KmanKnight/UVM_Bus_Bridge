class apb_monitor extends uvm_monitor;

    `uvm_component_utils(apb_monitor);
    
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
		
		if(!uvm_config_db#(virtual_apb_if)::get(this,"","vif",vif)) begin
			`uvm_fatal("APB_MONITOR", "Failed to get APB VIF")
		end
	endfunction
    
    // run phase
    task run_phase(uvm_phase phase);
		forever begin
		tr = apb_seq_item::type_id::create("tr);
		capture_pins(tr);
		ap.write(tr);
        end
    endtask
	
	function capture_pins(apb_seq_item tr);
		tr.addr <= vif.PADDR
		tr.write <= vif.PWRITE
		tr.wdata <= vif.PWDATA
		tr.rdata <= vif.PRDATA
		tr.slverr <= vif.PSLVERR
	endfunction

endclass
