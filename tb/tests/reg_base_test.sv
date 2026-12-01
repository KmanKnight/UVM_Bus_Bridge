class reg_base_test extends uvm_test;

	`uvm_component_utils(reg_base_test)
	
	bridge_env env;
	virtual ahb_if vif;
	
	function new(string name = "reg_base_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		env = bridge_env::type_id::create("env", this);
		
		if(!uvm_config_db#(virtual ahb_if)::get(this, "", "ahb_vif", vif)) begin
			`uvm_fatal("REG_TEST", "AHB_IF not configured")
		end
	endfunction
	
	task wait_for_reset_release();
	
		bit released;
		released = 0;
		
		repeat(1000) begin
			@(negedge vif.HCLK);
			
			if(vif.HRESETn == 1'b1) begin
				released = 1;
				break;
			end
		end
		
		if (!released) begin
			`uvm_warning("REG_RESET", "reset not released within 1000 clock cycles")
		end
		
		@(negedge vif.HCLK);
	
	endtask
	
	task check_register(uvm_reg rg, uvm_reg_data_t expected);
	
		uvm_status_e status;
		uvm_reg_data_t actual;
		
		rg.read(status, actual, UVM_FRONTDOOR);
		
		if (status != UVM_IS_OK) begin
			`uvm_error("REG_READ", $sformatf("%s read failed", rg.get_name()))
		end
		
		else if (actual !== expected) begin
			`uvm_error("REG_CHECK", $sformatf("%s expected=%08h actual=%08h", rg.get_name(), expected, actual))
		end
		
		else begin
			`uvm_info("REG_CHECK", $sformatf("%s matched %08h", rg.get_name(), actual), UVM_LOW)
		end
	
	endtask
	
	task write_register(uvm_reg rg, uvm_reg_data_t value);
	
		uvm_status_e status;
		
		rg.write(status, value, UVM_FRONTDOOR);
		
		if (status != UVM_IS_OK) begin
			`uvm_fatal("REG_WRITE", $sformatf("%s write failed", rg.get_name()))
		end
	
	endtask
	
endclass