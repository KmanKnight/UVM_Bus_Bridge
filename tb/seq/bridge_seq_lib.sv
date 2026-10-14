class bridge_seq_lib extends uvm_sequence_library #(ahb_seq_item);
	
	`uvm_object_utils(bridge_seq_lib)
	`uvm_sequence_library_utils(bridge_seq_lib)
	
	int unsigned  min_seqs = 500;
	int unsigned  max_seqs = 1000;
	
	local int unsigned seqs[$];
	local int unsigned seq_index;
	local int unsigned seqs_left;
	
	function new(string name = "bridge_seq_lib");
		super.new(name);
		init_sequence_library();
		selection_mode = UVM_SEQ_LIB_USER;
	endfunction
	
	virtual task pre_start();
	   int unsigned total = 0;
	   seqs.delete();
//	   foreach (sequences[i]) begin
//	       int unsigned quant = $urandom_range(max_seqs, min_seqs);
//	       seqs.push_back(quant);
//	       total += quant;
//	       `uvm_info("Seq_Lib",$sformatf("%s \t x%0d", sequences[i].get_type_name(), quant ), UVM_LOW)
//	   end
       for (int i = 0; i < sequences.size(); i++) begin
           int unsigned quant = $urandom_range(max_seqs, min_seqs);
	       seqs.push_back(quant);
	       total += quant;
	       `uvm_info("Seq_Lib",$sformatf("%s \t x%0d", sequences[i].get_type_name(), quant ), UVM_LOW)
       end

	   min_random_count = total;
	   max_random_count = total;
	   sequence_count = total;
	   seq_index = 0;
	   seqs_left = seqs[0];
	   `uvm_info("SEQ_LIB",$sformatf("  
	           \n****************************************
	           \n
	           \tFrom **SEQ_LIB**\n
	           \n
	           Beginning Sequence: %s  \n
	           Total Count:        %0d \n
	           Time:               %0t \n
	           \n
	           \n****************************************
	           ", sequences[seq_index].get_type_name(), seqs_left, $time)
	           ,UVM_LOW)
	endtask
	
	virtual task post_body();
	   $display($sformatf("Just finished the body for seq %0d"), seqs_left);
	endtask
	
	virtual task post_start();
	   $display($sformatf("Just finished seq %0d"), seqs_left);
	   $fflush;
	endtask
	
	virtual function int unsigned select_sequence(int unsigned max);
	   int unsigned index = seq_index;
	   $display($sformatf("Start of select_sequence\nIndex :       %0d\nSeqs Left :   %0d\nSeqs Size :   %0d", index, seqs_left, seqs.size()));
	   $fflush;
	   seqs_left--;
	   if (!seqs_left && seq_index + 1 < seqs.size()) begin
//	       $display("inside new sequence if block");
	       seq_index++;
	       seqs_left = seqs[seq_index];
	       `uvm_info("SEQ_LIB",$sformatf("  
	           \n****************************************
	           \n
	           \tFrom **SEQ_LIB**\n
	           \n
	           Beginning Sequence: %s  \n
	           Total Count:        %0d \n
	           Time:               %0t \n
	           \n
	           \n****************************************
	           ", sequences[seq_index].get_type_name(), seqs_left, $time)
	           ,UVM_LOW)
	   end
	   `uvm_info("Seqs_Left", $sformatf("%0d", seqs_left), UVM_LOW)
	   return index;
	endfunction
	
endclass