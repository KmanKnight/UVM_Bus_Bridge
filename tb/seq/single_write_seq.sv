class single_write_seq extends uvm_sequence #(ahb_seq_item);
	
	int NUM_TESTS = 1000;
	`uvm_object_utils(single_write_seq)
	
	function new(string name = "base_seq");
		super.new(name);
	endfunction
	
	task body();
		repeat (NUM_TESTS) begin
			req = ahb_seq_item::type_id::create("req");
			start_item(req);
			if(!req.randomize())
				`uvm_error("BODY", "Randomization failed")
			req.HWRITE 		<= 1;
			req.HTRANS 		<= 2'b10; //NONSEQ
			req.HSIZE  		<= 3'b010; //Word
			req.HBURST		<= 3'b000; //Single Item
			finish_item(req);
			idle_item();
			idle_item();
		end
	endtask
	task idle_item();
		req = ahb_seq_item::type_id::create("req");
		start_item(req);
		req.HWRITE 		<= 1;
		req.HTRANS 		<= 2'b00; //IDLE
		req.HSIZE 		<= 3'b000;
		req.HBURST 		<= 3'b000;
		req.HADDR 		<= 8'h00000000;
		req.HWDATA 		<= 8'h00000000;
		finish_item(req);
	endtask
endclass

