//XTP-28

class mid_reset_seq extends base_seq;
	
	int NUM_TESTS = 50;
	`uvm_object_utils(mid_reset_seq)
//	this.new("single_write_seq");
    
    function new(string name = "mid_reset_seq");
		super.new(name);
	endfunction
	
	task body();
	       
	    `uvm_info("XTP_LINK", "XTP_LINK: reset_mid_transfer", UVM_FULL)
	
		repeat (NUM_TESTS) begin
			norm_item();
			norm_item();
			reset_item();
		end
	endtask
	
	task reset_item();
		req = ahb_seq_item::type_id::create("req");
		start_item(req);
		if(!req.randomize() with {HADDR < 32'hEFF; })
			`uvm_error("BODY", "Randomization failed")
		req.HRESETn		<= 1;
		req.is_mid_reset = 1;
		req.HTRANS 		<= 2'b10; //NONSEQ
		req.HSIZE  		<= 3'b010; //Word
		req.HBURST		<= 3'b000; //Single Item
		req.CURRENT_TEST <= 28;
		finish_item(req);
	endtask
	task norm_item();
		req = ahb_seq_item::type_id::create("req");
		start_item(req);
		if(!req.randomize() with {HADDR < 32'hEFF; })
			`uvm_error("BODY", "Randomization failed")
		req.HRESETn		<= 1;
		req.is_mid_reset = 0;
		req.HTRANS 		<= 2'b10; //NONSEQ
		req.HSIZE  		<= 3'b010; //Word
		req.HBURST		<= 3'b000; //Single Item
		req.CURRENT_TEST <= 28;
		finish_item(req);
	endtask
	
	
	virtual task post_body();
	   $display("post_body seq");
	endtask
endclass

