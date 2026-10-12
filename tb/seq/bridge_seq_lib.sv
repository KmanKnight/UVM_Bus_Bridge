class bridge_seq_lib extends uvm_sequence_library #(ahb_seq_item);
	
	`uvm_object_utils(bridge_seq_lib)
	`uvm_sequence_library_utils(bridge_seq_lib)
	
	function new(string name = "bridge_seq_lib");
		super.new(name);
		init_sequence_library();
	endfunction
	
endclass