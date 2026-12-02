// This test covers XTP-28

class address_error_test extends uvm_test;
	`uvm_component_utils(address_error_test)
	
	bridge_env env;
	
	function new(string name="address_error_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	   super.build_phase(phase);
	   env = bridge_env::type_id::create("env",this);
	endfunction
	
	task run_phase(uvm_phase phase);
        address_error_seq seq;
        reset_seq reset;
		
		phase.raise_objection(this);
		
		reset = reset_seq::type_id::create("seq");
        reset.start(env.m_a_agent.sequencer);
        
        repeat(5000) begin
        seq = address_error_seq::type_id::create("seq");
        seq.start(env.m_a_agent.sequencer);
        end
        phase.drop_objection(this);
	endtask
	
endclass