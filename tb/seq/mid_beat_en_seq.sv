// XTP 41
class mid_beat_en_seq extends uvm_sequence #(ahb_seq_item);

	`uvm_object_utils(mid_beat_en_seq)
	
	function new(string name = "mid_beat_en_seq");
		super.new(name);
	endfunction
	
	task body();
		bit [31:0] first_addr;
		
		// enable the bridge
		req = ahb_seq_item::type_id::create("enable_req");
		
		start_item(req);
		
		req.HRESETn = 1;
		req.HWRITE = 1;
		req.HADDR = 32'h0000_0F00;
		req.HWDATA = 32'h0000_0071;
		req.HTRANS = 2'b10; // NONSEQ
		req.HSIZE = 3'b010; // WORD
		req.HBURST = 3'b000; // SINGLE
		req.CURRENT_TEST = 41;
		
		finish_item(req);
		
		// first peripheral beat
		req = ahb_seq_item::type_id::create("first_beat");
		
		start_item(req);
		
		if(!req.randomize() with {HADDR < 32'hEFC; HWRITE == 1'b1;}) begin 
		  `uvm_error("XTP41", "First beat randomization fail")
		end
		
		first_addr = req.HADDR;
		
		req.HRESETn = 1;
		req.HTRANS = 2'b10; // NONSEQ
		req.HSIZE = 3'b010; // WORD
		req.HBURST = 3'b001; // INCR
		req.CURRENT_TEST = 41;
		
		finish_item(req);
		
		// clear enable
		start_item(req);
		
		req.HRESETn = 1;
		req.HWRITE = 1;
		req.HADDR = 32'h0000_0F00;
		req.HWDATA = 32'h0000_0070;
		req.HTRANS = 2'b10; // NONSEQ
		req.HSIZE = 3'b010; // WORD
		req.HBURST = 3'b000; // SINGLE
		req.CURRENT_TEST = 41;
		
		finish_item(req);
		
		// attempt the following beat
		req = ahb_seq_item::type_id::create("second_beat");
		
		start_item(req);
		
		req.HRESETn = 1;
		req.HWRITE = 1;
		req.HADDR = first_addr + 32'd4;
		req.HWDATA = 32'h6767_6767;
		req.HTRANS = 2'b11; // SEQ
		req.HSIZE = 3'b010; // WORD
		req.HBURST = 3'b001; // INCR
		req.CURRENT_TEST = 41;
		
		finish_item(req);
		
		// bus idle
		start_item(req);
		
		req.HRESETn = 1;
		req.HWRITE = 0;
		req.HADDR = 0;
		req.HWDATA = 0;
		req.HTRANS = 2'b00; // IDLE
		req.HSIZE = 3'b010;
		req.HBURST = 3'b000;
		req.CURRENT_TEST = 41;
		
		finish_item(req);
		
	endtask

endclass