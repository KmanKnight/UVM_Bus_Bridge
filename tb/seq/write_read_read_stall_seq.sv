// XTP 41

class write_read_read_stall_seq extends uvm_sequence #(ahb_seq_item);

	`uvm_object_utils(write_read_read_stall_seq)
	
	function new(string name = "write_read_read_stall_seq");
		super.new(name);
	endfunction
	
	task body();
	
	    // enable bridge
		req = ahb_seq_item::type_id::create("enable_req");		
		
		start_item(req);
		
		req.HRESETn = 1;
		req.HWRITE = 1;
		req.HADDR = 32'h0000_0F00;
		req.HWDATA = 32'h0000_0071;
		req.HTRANS = 2'b10;
		req.HSIZE = 3'b010;
		req.HBURST = 3'b000;
		req.CURRENT_TEST = 42;
		
		finish_item(req);
		
		
		// transfer 0 - write
		// transfer 1 - normal read
		// transfer 2 - stalled read
		for (int i = 0; i < 3; i++) begin
		  req = ahb_seq_item::type_id::create($sformatf("transfer_%0d", i));
		
		  start_item(req);
		  
		  req.HRESETn = 1;
		  req.HWRITE = (i == 0);
		  req.HADDR = 32'h0000_0100;
		  req.HWDATA = (i == 0) ? 32'h6767_6767 : 32'b0;
		  req.HTRANS = 2'b10; // NONSEQ
		  req.HSIZE = 3'b010; // WORD
		  req.HBURST = 3'b000; // SINGLE
		  req.CURRENT_TEST = 42;
		  
		  finish_item(req);
		
		`uvm_info("XTP_LINK", "XTP_LINK: write_read_read_stall", UVM_NONE)
		
		tr = ahb_seq_item::type_id::create("tr");
		
		// idle
		req = ahb_seq_item::type_id::create("idle_req");
		
		start_item(req);
		
		req.HRESETn = 1;
		req.HWRITE = 0;
		req.HADDR = 0;
        req.HWDATA = 0;
        req.HTRANS = 2'b00;
        req.HSIZE = 3'b010;
        req.HBURST = 3'b000;
        req.CURRENT_TEST = 42;
        		
		finish_item(req);
		
	endtask

endclass