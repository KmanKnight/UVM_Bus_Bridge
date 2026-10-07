// This test covers XTP-13

class single_write_test extends uvm_test;
	`uvm_component_utils(single_read_test)
	
	bridge_env env;
	
	function new(string name="single_read_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	   super.build_phase(phase);
	   env = bridge_env::type_id::create("env",this);
	endfunction
	
	task run_phase(uvm_phase phase);
        single_read_seq seq;
        
        phase.raise_objection(this);
        
        seq = single_read_seq::type_id::create("seq");
        seq.start(env.m_a_agent.sequencer);
        
        phase.drop_objection(this);
	endtask
	
endclass