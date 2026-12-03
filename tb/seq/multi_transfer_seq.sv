// XTP-15

class multi_transfer_seq extends base_seq;
	
	int NUM_TESTS = 1;
	
	int hburst_num;
	int rand_count;
	int write_cntl;
	int num_items;
	int temp = 0;
	
//	int hburst_quant[bit[2:0]];
//	hburst_quant[3'b000] = 1;
//	hburst_quant[3'b011] = 4;
//	hburst_quant[3'b101] = 8;
//	hburst_quant[3'b111] = 16;
	
	
	`uvm_object_utils(multi_transfer_seq)
//	this.new("single_write_seq");
    
    function new(string name = "multi_transfer_seq");
		super.new(name);
	endfunction
	
	task body();
	
	   `uvm_info("XTP_LINK", "XTP_LINK: back_to_back_transfer", UVM_FULL)
	
		repeat (NUM_TESTS) begin
			req = ahb_seq_item::type_id::create("req");
			start_item(req);
			if(!req.randomize() with {HADDR < 32'hEFF; })
				`uvm_error("BODY", "Randomization failed")
			req.HRESETn				<= 1;
			write_cntl				<= req.HWRITE;
			req.HTRANS 				<= 2'b10; //NONSEQ
			req.HSIZE  				<= 3'b010; //Word
			hburst_num				<= req.HBURST;
			rand_count       	    <= req.rand_inc_count;
			req.CURRENT_TEST 		<= 15;
			req.multi_trans         <= 1;
			finish_item(req);
			
			case (hburst_num)
			     3'b000: num_items = 0;
			     3'b001: num_items = rand_count;
			     3'b011: num_items = 4;
			     3'b101: num_items = 8;
			     3'b111: num_items = 16;
			     default: num_items = 0;
			endcase
			
			repeat(num_items - 1) begin 
			    temp++;
				req = ahb_seq_item::type_id::create("req");
				start_item(req);
				if(!req.randomize() with {HADDR < 32'hEFF; })
					`uvm_error("BODY", "Randomization failed")
				req.HRESETn		<= 1;
				req.HWRITE		<= write_cntl;
				req.HTRANS		<= 2'b11;
				req.HSIZE		<= 3'b010;
				req.HBURST		<= hburst_num;
				req.CURRENT_TEST 		<= 15;
				req.multi_trans         <= temp == num_items - 1 ? 0 : 1;
				finish_item(req);
				if (req.HRESP) break;		
			end
		end
	endtask
endclass