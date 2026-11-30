// stimulus for XTP 42
class write_read_read_stall_test extends reg_base_test;

	`uvm_component_utils(write_read_read_stall_test)
	
	function new(string name = "write_read_read_stall_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	
		// uvm_config_db#(int)::set(this, "*", "stall_read_transfer", 2); 
		// will add stall read number in apb responder
		
		uvm_config_db#(int)::set(this, "*", "wait_states_min", 3);
		
		uvm_config_db#(int)::set(this, "*", "wait_states_max", 3);
		
		uvm_config_db#(bit)::set(this, "*", "inject_pslverr", 3);
		
		super.build_phase(phase);
		
	
	endfunction
	
	task run_phase(uvm_phase phase);
	
		write_read_read_stall_seq seq;
		reset_seq reset;
		
		phase.raise_objection(this);
		
		reset = reset_seq::type_id::create("seq");
        reset.start(env.m_a_agent.sequencer);
		
		repeat(100) begin
		fork
		  begin
		      wait_for_reset_release();
		      
		      seq = write_read_read_stall_seq::type_id::create("seq");
		      seq.start(env.m_a_agent.sequencer);
		      
		      repeat (8) @(negedge vif.HCLK);
		  end
		  
		  begin
		      repeat (1200) @(negedge vif.HCLK);
		          `uvm_fatal("XTP42_TIMEOUT", "XTP42 did not finish in 1200 clock")
		  end
		  
		join_any
		disable fork;
		endmodule  
		
		phase.drop_objection(this);
	
	endtask

endclass