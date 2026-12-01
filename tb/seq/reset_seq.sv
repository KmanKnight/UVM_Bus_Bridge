class reset_seq extends base_seq;

	`uvm_object_utils(reset_seq)
    
    function new(string name = "reset_seq");
		super.new(name);
	endfunction
	
	task body();
	
	    `uvm_info("XTP_LINK", "XTP_LINK: init_reset", UVM_FULL)
	
		req = ahb_seq_item::type_id::create("req");
		start_item(req);
		if(!req.randomize())
			`uvm_error("BODY", "Randomization failed")
		req.HRESETn		<= 0;
		req.HWRITE 		<= 1;
		req.HADDR 		<= 0;
		req.HWDATA 		<= 0;
		req.HTRANS 		<= 2'b10; //NONSEQ
		req.HSIZE  		<= 3'b010; //Word
		req.HBURST		<= 3'b000; //Single Item
		finish_item(req);
	endtask
endclass