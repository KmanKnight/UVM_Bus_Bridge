// XTP 41

class mid_beat_en_seq extends uvm_sequence #(ahb_seq_item);

	`uvm_object_utils(mid_beat_en_seq)
	
	function new(string name = "mid_beat_en_seq);
		super.new(name);
	endfunction
	
	task body();
		ahb_seq_item tr;
		
		tr = ahb_seq_item::type_id::create("tr");
		
		start_item(tr);
		
		
		
		finish_item(tr);
		
	endtask

endclass