class bridge_seq_lib extends uvm_sequence_library #(ahb_seq_item);
	
	`uvm_object_utils(bridge_seq_lib)
	`uvm_sequence_library_utils(bridge_seq_lib)
	
	int unsigned  min_seqs = 500;
	int unsigned  max_seqs = 500;
	
	bit SHUFFLE_EN;
	
	local int unsigned seqs[$];
	local int unsigned seq_index;
	local int unsigned seqs_left;
	
	
	local int unsigned prng_state = 32'hACE1_1234;

    function int unsigned next_rand(int unsigned bound);
        prng_state ^= (prng_state << 13);
        prng_state ^= (prng_state >> 17);
        prng_state ^= (prng_state << 5);
        return (bound > 0) ? (prng_state % bound) : 0;
    endfunction
	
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
       uvm_config_db#(bit)::get(null, "", "shuffle_en", SHUFFLE_EN);
       for (int i = 0; i < sequences.size(); i++) begin
           int unsigned quant = $urandom_range(max_seqs, min_seqs);
	       seqs.push_back(quant);
	       total += quant;
//	       `uvm_info("Seq_Lib",$sformatf("%s \t x%0d", sequences[i].get_type_name(), quant ), UVM_LOW)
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
//	   $display($sformatf("Just finished the body for seq %0d"), seqs_left);
	endtask
	
	virtual task post_start();
//	   $display($sformatf("Just finished seq %0d"), seqs_left);
//	   $fflush;
	endtask
	
	virtual function int unsigned select_sequence(int unsigned max);
	   int unsigned index;
	   int unsigned valid_indices[$];
	   
//	   if(SHUFFLE_EN) begin
//	       foreach (seqs[i]) begin
//	           if (seqs[i] > 0) 
//	               valid_indices.push_back(i);
//	       end
	       
//	       if (valid_indices.size() > 0) begin
//	           index = next_rand(valid_indices.size() - 1);
//	           seqs[index]--;
//	       end
//	   end
//	   else begin
	       index = seq_index;
	       seqs_left--;
	       if (!seqs_left && seq_index + 1 < seqs.size()) begin
	           seq_index++;
	           seqs_left = seqs[seq_index];
	       end
//	   end
	   return index;
	endfunction
	
	//Body task modified from uvm_sequence_library.svh
	// Done to prevent kernel error
	virtual task body();  
     uvm_object_wrapper wrap;
     uvm_phase starting_phase = get_starting_phase();
      
     if (do_not_randomize)
       m_get_config();
   
     m_safe_raise_starting_phase({"starting sequence library ",get_full_name()," (", get_type_name(),")"});
   
     `uvm_info("SEQLIB/START",
        $sformatf("Starting sequence library %s in %s phase: %0d iterations in mode %s", get_type_name(), (starting_phase != null ? starting_phase.get_name() : "unknown"), sequence_count, selection_mode.name()),UVM_LOW)
   
      `uvm_info("SEQLIB/SPRINT",{"\n",sprint(uvm_default_table_printer)},UVM_FULL)
   
       for (int i=1; i<=sequence_count; i++) begin
         int user_selection;
         user_selection = select_sequence(sequences.size()-1);
         if (user_selection >= sequences.size()) begin
           `uvm_error("SEQLIB/USER_FAIL", "User sequence selection out of range")
           wrap = REQ::get_type();
         end
         else begin
           wrap = sequences[user_selection];
         end
         execute(wrap);
       end
    
     `uvm_info("SEQLIB/DSTRB",$sformatf("%p",seqs_distrib),UVM_HIGH)
   
     m_safe_drop_starting_phase({"starting sequence library ",get_full_name()," (", get_type_name(),")"});
   
   endtask
	
endclass