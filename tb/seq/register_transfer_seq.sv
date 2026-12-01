class register_transfer_seq extends base_seq;

    int NUM_TESTS = 1;
    
    //for timeout test
    bit directed_write = 0;
    bit [31:0] target_addr = 32'hF00;
    bit [31:0] target_data = 32'h81;
    
	`uvm_object_utils(register_transfer_seq)
	
	function new(string name = "register_transfer_seq");
		super.new(name);
	endfunction
	
	task body();
	
	   `uvm_info("XTP_LINK", "XTP_LINK: register_transfer", UVM_NONE)
	   
	   
//        `uvm_error("XTP_INJECT", "Intentional failure")
	
	   repeat(NUM_TESTS) begin
	       req = ahb_seq_item::type_id::create("req");
	       start_item(req);
	       if (!req.randomize() with {HADDR inside {[32'hF00:32'hF0C]}; } )
	       	`uvm_error("register_transfer_seq", "Randomization Failed")
            
//            if (directed_write) begin
            
//                if (!req.randomize() with {
//                    HADDR  == local::target_addr;
//                    HWRITE == 1'b1;
//                    HWDATA == local::target_data;
//                })
//                    `uvm_fatal("REG_SEQ", "Directed register write failed")
            
//            end
            else begin
            
                if (!req.randomize() with {
                    HADDR inside {[32'hF00:32'hF0C]};
                })
                    `uvm_error("REG_SEQ", "Randomization Failed")
            
            end

	       req.HRESETn		<= 1;
	       req.HTRANS 		<= 2'b10; //NONSEQ
	       req.HSIZE  		<= 3'b010; //Word
	       req.HBURST		<= 3'b000; //Single Item
	       req.CURRENT_TEST <= 7;
	       finish_item(req);
	   end
	endtask
endclass