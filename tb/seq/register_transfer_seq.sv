class register_transfer_seq.sv extends base_seq;

	`uvm_object_utils(register_transfer_seq)
	
	function new(string name = "register_transfer_seq");
		super.new(name);
	endfunction
	
	task body();
		req = ahb_seq_item::type_id::create("req");
		start_item(req);
		if (!req.randomize() with {addr inside {[32h'F00:32h'F0C]}}
			`uvm_error("register_transfer_seq", "Randomization Failed")
		req.HRESETn		<= 1;
		req.HTRANS 		<= 2'b10; //NONSEQ
		req.HSIZE  		<= 3'b010; //Word
		req.HBURST		<= 3'b000; //Single Item
		finish_item(req);
	endtask
endclass