class reg_rw_test extends uvm_base_test;

	`uvm_component_utils(reg_rw_test)
	
	bridge_env env;
	
	function new (string name = "reg_rw_test", uvm_component parent = null)
		super.new(name, parent);
	endfunction
	
	task check_ctrl_mirror();
		uvm_status_e status;
		
		env.ral.CTRL.mirror(status, UVM_CHECK, UVM_FRONTDOOR);
		
		if (status != UVM_IS_OK) begin
			`uvm_error("CTRL_MIRROR", "CTRL mirror read failed")
		end
	
	endtask
	
	task run_phase(uvm_phase phase);
		
		phase.raise_objection(this);
		
		wait_for_reset_release();
		env.ral.reset();
		
		write_register(env.ral.CTRL, 32'h00000021);
		check_ctrl_mirror();
		check_register(env.ral.CTRL, 32'h00000021);
		
		write_register(env.ral.CTRL, 32'h00000020);
		check_ctrl_mirror();
		check_register(env.ral.CTRL, 32'h00000020);
		
		write_register(env.ral.CTRL, 32'h00000071);
		check_ctrl_mirror();
		check_register(env.ral.CTRL, 32'h00000071);
		
		phase.drop_objection(this);

	endtask
	
endclass