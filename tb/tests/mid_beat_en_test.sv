// This is the stimulus for XTP 41

class mid_beat_en_test extends reg_base_test;

	`uvm_component_utils(mid_beat_en_test)
	
	function new(string name = "mid_beat_en_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	
		uvm_config_db#(int)::set(this, "*", "wait_states_min", 0);
		uvm_config_db#(int)::set(this, "*", "wait_states_max", 0);
		uvm_config_db#(bit)::set(this, "*", "inject_pslverr", 0);
		
		super.build_phase(phase);
	
	endfunction
	
	task run_phase(uvm_phase phase);
	
		mid_beat_en_seq seq;
		reset_seq reset;
		
		phase.raise_objection(this);
		
		reset = reset_seq::type_id::create("seq");
        reset.start(env.m_a_agent.sequencer);
		
		repeat(5000) begin
		//wait_for_reset_release();
		
		seq = mid_beat_en_seq::type_id::create("seq");
		seq.start(env.m_a_agent.sequencer);
		
		repeat (8) @(negedge vif.HCLK);
		end
		phase.drop_objection(this);
	
	endtask
	
endclass