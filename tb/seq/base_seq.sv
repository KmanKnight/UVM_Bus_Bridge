class base_seq extends uvm_sequence #(ahb_seq_item);
	
	function new(string name = "base_seq");
		super.new(name);
	endfunction
	
	task body();
		repeat (n) begin
			req = ahb_seq_item::type_id::create("req");
			start_item(req);
			if(!req.randomize())
				`uvm_error("BODY", "Randomization failed")
			//TEST CODE
			finish_item(req);
		end
	endtask
endclass