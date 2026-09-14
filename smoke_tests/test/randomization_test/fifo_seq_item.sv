class fifo_seq_item extends uvm_sequence_item;

    rand bit wr_en, rd_en;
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
    
//    constraint c_no_idle {
//        !(wr_en == 0 && rd_en == 0);
//    }
    constraint more_write {
        soft wr_en dist {1 := 90, 0 := 10};
        rd_en == !wr_en;
    }
//    constraint more_read {
//        rd_en dist {1 := 7, 0 := 3};
//        wr_en dist {1 := 3, 0 := 7};
//    }
endclass
