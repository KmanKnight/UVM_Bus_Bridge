class reg_rw_test extends reg_base_test;

	`uvm_component_utils(reg_rw_test)
	
	bridge_env env;
	
	function new (string name = "reg_rw_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	task check_ctrl_mirror();
		uvm_status_e status;
		
		env.reg_model.CTRL.mirror(status, UVM_CHECK, UVM_FRONTDOOR);
		
		if (status != UVM_IS_OK) begin
			`uvm_error("CTRL_MIRROR", "CTRL mirror read failed")
		end
	
	endtask
	
	task run_phase(uvm_phase phase);
		reset_seq reset;
		
		phase.raise_objection(this);
		
		reset = reset_seq::type_id::create("seq");
        reset.start(env.m_a_agent.sequencer);
		
		repeat(100) begin
		wait_for_reset_release();
		env.reg_model.reset();
		
		write_register(env.reg_model.CTRL, 32'h00000021);
		check_ctrl_mirror();
		check_register(env.reg_model.CTRL, 32'h00000021);
		
		write_register(env.reg_model.CTRL, 32'h00000020);
		check_ctrl_mirror();
		check_register(env.reg_model.CTRL, 32'h00000020);
		
		write_register(env.reg_model.CTRL, 32'h00000071);
		check_ctrl_mirror();
		check_register(env.reg_model.CTRL, 32'h00000071);
		end
		phase.drop_objection(this);

	endtask
	
endclass