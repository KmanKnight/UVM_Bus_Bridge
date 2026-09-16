class fifo_seq_item extends uvm_sequence_item;

    rand bit wr_en;
    bit rd_en;
    rand bit [7:0] wr_data;
    
    bit full, empty;
    bit [7:0] rd_data;
    
    `uvm_object_utils_begin(fifo_seq_item)
        `uvm_field_int(wr_en,   UVM_ALL_ON)
        `uvm_field_int(rd_en,   UVM_ALL_ON)
        `uvm_field_int(wr_data, UVM_ALL_ON)
        `uvm_field_int(rd_data, UVM_ALL_ON)
        `uvm_field_int(full,    UVM_ALL_ON)
        `uvm_field_int(empty,   UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "fifo_seq_item");
        super.new(name);
    endfunction
    
    
    constraint more_write {
        wr_en dist {1 := 70, 0 := 30};
    }
    constraint data_dist {
        wr_data dist {['h00:'h10] :/ 70, ['h11:'hff] :/ 30};
    }

    function void post_randomize();
        rd_en = !wr_en;
    endfunction

endclass
