class base_seq extends uvm_sequence #(ahb_seq_item);
	
	function new(string name = "base_seq");
		super.new(name);
	endfunction
	
	task idle_item();
		req = ahb_seq_item::type_id::create("req");
		start_item(req);
		req.HRESETn		<= 1;
		req.HWRITE 		<= 1;
		req.HTRANS 		<= 2'b00; //IDLE
		req.HSIZE 		<= 3'b010;
		req.HBURST 		<= 3'b000;
		req.HADDR 		<= 32'h00000000;
		req.HWDATA 		<= 32'h42424242;
		finish_item(req);
	endtask
	
//	task body();
//		repeat (n) begin
//			req = ahb_seq_item::type_id::create("req");
//			start_item(req);
//			if(!req.randomize())
//				`uvm_error("BODY", "Randomization failed")
//			//TEST CODE
//			finish_item(req);
//		end
//	endtask
endclass