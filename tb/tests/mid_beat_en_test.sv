// This is the stimulus for XTP 41

class mid_beat_en_test extends reg_base_test;

	`uvm_component_utils(mid_beat_en_test)
	
	function new(string name = "mid_beat_en_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	
	endfunction
	
	task run_phase(uvm_phase phase);
	
		mid_beat_en_seq seq;
		
		phase.raise_objection(this);
		
		wait_for_reset_release();
		
		// write_register
		
		seq = mid_beat_en_seq::type_id::create("seq");
		seq.start(env.m_a_agent.sequencer);
		
		phase.drop_objection(this);
	
	endtask
	
endclass