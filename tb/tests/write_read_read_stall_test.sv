// stimulus for XTP 42
class write_read_read_stall_test extends reg_base_test;

	`uvm_component_utils(write_read_read_stall_test)
	
	function new(string name = "write_read_read_stall_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	
		// uvm_config_db
	
	endfunction
	
	task run_phase(uvm_phase phase);
	
		write_read_read_stall_seq seq;
		
		phase.raise_objection(this);
		
		wait_for_reset_release();
		
		// write_register
		
		seq = write_read_read_stall_seq::type_id::create("seq");
		seq.start(env.m_a_agent.sequencer);
		
		phase.drop_objection(this);
	
	endtask

endclass