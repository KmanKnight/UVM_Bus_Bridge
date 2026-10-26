class single_write_seq extends base_seq;
	
	int NUM_TESTS = 1;
	`uvm_object_utils(single_write_seq)
//	this.new("single_write_seq");
    
    function new(string name = "single_write_seq");
		super.new(name);
	endfunction
	
	task body();
		repeat (NUM_TESTS) begin
			req = ahb_seq_item::type_id::create("req");
			start_item(req);
			if(!req.randomize() with {HADDR < 32'hEFF; })
				`uvm_error("BODY", "Randomization failed")
			req.HRESETn		<= 1;
			req.HWRITE 		<= 1;
			req.HTRANS 		<= 2'b10; //NONSEQ
			req.HSIZE  		<= 3'b010; //Word
			req.HBURST		<= 3'b000; //Single Item
			req.CURRENT_TEST <= 12;
			finish_item(req);
			$display("Finish item");
			$fflush;
//			idle_item();
//			idle_item();
		end
	endtask
	
	virtual task post_body();
	   $display("post_body seq");
	endtask
endclass

