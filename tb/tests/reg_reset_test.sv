// This test covers XTP 26

class reg_reset_test extends reg_base_test;
	
	`uvm_component_utils(reg_reset_test)
	
	// bridge_env env;
	
	function new (string name = "reg_reset_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	// function void build_phase(uvm_phase phase);
	//	super.build_phase(phase);
	//	env = bridge::type_id::create("env", this);
	// endfunction
	
	task run_phase(uvm_phase phase);
		
		phase.raise_objection(this);
		
		wait_for_reset_release();
		
		env.reg_model.reset();
		
		check_register(env.reg_model.CTRL, 32'h00000071);
		check_register(env.reg_model.STATUS, 32'h00000001);
		check_register(env.reg_model.ERROR_ADDR, 32'h00000000);
		check_register(env.reg_model.ERROR_INFO, 32'h00000000);
		
		phase.drop_objection(this);

	endtask
	
endclass