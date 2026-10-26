// This test covers XTP-15

class multi_transfer_test extends uvm_test;
	`uvm_component_utils(multi_transfer_test)
	
	bridge_env env;
	
	function new(string name="multi_transfer_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	   super.build_phase(phase);
	   env = bridge_env::type_id::create("env",this);
	endfunction
	
	task run_phase(uvm_phase phase);
        multi_transfer_seq seq;
        
        phase.raise_objection(this);
        
        seq = multi_transfer_seq::type_id::create("seq");
        seq.start(env.m_a_agent.sequencer);
        
        phase.drop_objection(this);
	endtask
	
endclass