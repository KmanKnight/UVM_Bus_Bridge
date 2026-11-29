// XTP 41

class write_read_read_stall_seq extends uvm_sequence #(ahb_seq_item);

	`uvm_object_utils(write_read_read_stall_seq)
	
	function new(string name = "write_read_read_stall_seq");
		super.new(name);
	endfunction
	
	task body();
		ahb_seq_item tr;
		
		`uvm_info("XTP_LINK", "XTP_LINK: write_read_read_stall", UVM_NONE)
		
		tr = ahb_seq_item::type_id::create("tr");
		
		start_item(tr);
		
		// tr.HADDR
		tr.CURRENT_TEST = 42;
		tr.is_mid_reset = 1'b0;
		
		finish_item(tr);
		
	endtask

endclass