class fifo_sequence extends uvm_sequence #(fifo_seq_item);

    int wr_seq_count;
    int rd_seq_count;
    int ldc;
    int hdc;
    `uvm_object_utils(fifo_sequence)
    
    function new(string name = "fifo_sequence");
        super.new(name);
    endfunction
    
    task body();
        repeat(1000) begin
            req = fifo_seq_item::type_id::create("req");
//            `uvm_info("SEQ", $sformatf("Created type: %s", req.get_type_name()), UVM_LOW)
            start_item(req);
            if (!req.randomize())
                `uvm_error("BODY", "Randomization failed")
            if (req.wr_en) wr_seq_count++; else rd_seq_count++;
            if (req.wr_data <= 'h10) ldc++; else hdc++;
            finish_item(req);
        end
        
        `uvm_info("SEQ",$sformatf("\n\nwr = %0d \nrd = %0d \nldc = %0d \nhdc = %0d\n\n", wr_seq_count, rd_seq_count,ldc,hdc), UVM_LOW);
    endtask
    
endclass