// This test uses the seq library

class lib_test extends uvm_test;
	`uvm_component_utils(lib_test)
	
	bridge_env env;
	
	uvm_object_wrapper seq_types[$] = '{
            address_error_seq::get_type(),
            reset_seq::get_type(),  
            single_write_seq::get_type(),
            register_transfer_seq::get_type(),          
            single_read_seq::get_type(),
            multi_transfer_seq::get_type(),
	        mid_reset_seq::get_type()
		

//		    soft_reset_seq::get_type(),
//            stall_transfer_seq::get_type(),
//            target_error_init_seq::get_type(),
//            timeout_stall_seq::get_type(),
//            register_transfer_seq::get_type(),
//            write_read_read_stall_seq::get_type(),
//	        mid_beat_en_seq::get_type(),
//            timeout_error_init_seq::get_type(),
//            soft_reset_mid_transfer_seq::get_type()

	};
	
	function new(string name="lib_test", uvm_component parent = null);
		super.new(name, parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
	   super.build_phase(phase);
	   env = bridge_env::type_id::create("env",this);
//	   uvm_top.set_report_verbosity_level(UVM_FULL);
//	   // 'this' refers to the current component (e.g., the env or test)
//       this.set_report_verbosity_level_hier(UVM_DEBUG); 

	endfunction
	
	task run_phase(uvm_phase phase);
        
		reset_seq r_seq;
		bridge_seq_lib seq_lib;
		r_seq = reset_seq::type_id::create("r_seq");
		
		//Seq Library code section from https://www.edaplayground.com/x/5EZC
		
		
		seq_lib = bridge_seq_lib::type_id::create("seq_lib");
		seq_lib.add_sequences( seq_types );
		if (!seq_lib.randomize()) `uvm_error(get_type_name(), "Failed to randomize")
		
//		`uvm_info("SEQ_LIB", $sformatf("Seq Library has %0d sequences", seq_lib.sequences.size() ), UVM_NONE) 
		
        phase.raise_objection(this);
        
		r_seq.start(env.m_a_agent.sequencer);
		$display("Finished reset test");
        seq_lib.start(env.m_a_agent.sequencer);
        //$display("Finished lib test");
        
        phase.drop_objection(this);
	endtask
	
endclass