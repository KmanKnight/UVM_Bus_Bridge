// This test covers XTP-12

class single_write_test extends uvm_test;
	`uvm_component_utils(single_write_test)
	
	bridge_env env;
	
	function new(string name="single_write_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	   super.build_phase(phase);
	   env = bridge_env::type_id::create("env",this);
	endfunction
	
	task run_phase(uvm_phase phase);
        single_write_seq seq;
        reset_seq r_seq;
        r_seq = reset_seq::type_id::create("r_seq");
        
        
        phase.raise_objection(this);
        r_seq.start(env.m_a_agent.sequencer);
        reset_seq reset;
		
		phase.raise_objection(this);
		
		reset = reset_seq::type_id::create("seq");
        reset.start(env.m_a_agent.sequencer);
        
        repeat(100) begin
            seq = single_write_seq::type_id::create("seq");
            seq.start(env.m_a_agent.sequencer);
        end
        phase.drop_objection(this);
	endtask
	
endclass