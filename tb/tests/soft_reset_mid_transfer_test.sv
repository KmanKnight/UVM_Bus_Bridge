// XTP 11: soft reset during a stalled peripheral write
class soft_reset_mid_transfer_test extends reg_base_test;

	`uvm_component_utils(soft_reset_mid_transfer_test)
	
	function new(string name = "soft_reset_mid_transfer_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	
		uvm_config_db#(int)::set(this, "*", "stall_read_number", 0); 
		uvm_config_db#(int)::set(this, "*", "wait_states_min", 8);
		uvm_config_db#(int)::set(this, "*", "wait_states_max", 8);
		uvm_config_db#(bit)::set(this, "*", "inject_pslverr", 1'b0);
		
		super.build_phase(phase);
	endfunction
	
	task run_phase(uvm_phase phase);
		reset_seq reset;
		soft_reset_mid_transfer_seq seq;
		
		phase.raise_objection(this);
		
		reset = reset_seq::type_id::create("reset");
		reset.start(env.m_a_agent.sequencer);
		
		seq = soft_reset_mid_transfer_seq::type_id::create("seq");
		seq.start(env.m_a_agent.sequencer);
		
		phase.drop_objection(this);
		
	endtask

endclass