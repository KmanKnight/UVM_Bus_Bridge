// XTP 11 - issue a soft reset while a peripheral write is stalled
class soft_reset_mid_transfer_seq extends uvm_sequence #(ahb_seq_item);

	`uvm_object_utils(soft_reset_mid_transfer_seq)
	
	function new(string name = "soft_reset_mid_transfer_seq");
		super.new(name);
	endfunction
	
	// bit is_soft_reset_mid_transfer = 1'b0;
	
	task body();
	
		ahb_seq_item tr;
		
		tr = ahb_seq_item::type_id::create("stalled_write");
		start_item(tr);
		
		`uvm_info("XTP_LINK","XTP_LINK: soft_reset_mid_transfer",UVM_LOW)
		
		tr.HRESETn = 1'b1;
		tr.HSEL = 1'b1;
		tr.HREADY_IN =  1'b1;
		tr.HWRITE = 1'b1;
		tr.HTRANS = 2'b10;
		tr.HSIZE = 3'b010;
		tr.HBURST = 3'b000;
		tr.multi_trans = 1'b0;
		tr.HADDR = 32'h0000_0100;
        tr.HWDATA = 32'hA5A5_5A5A;
		tr.CURRENT_TEST = 11;
		tr.is_mid_reset = 1'b0;
//		tr.is_soft_reset_mid_transfer = 1'b1;
		
		finish_item(tr);
	
	endtask

endclass