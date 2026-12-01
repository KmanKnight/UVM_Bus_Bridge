// XTP 33
class target_error_init_seq extends uvm_sequence #(ahb_seq_item);

    `uvm_object_utils(target_error_init_seq)
    
    function new(string name = "target_error_seq");
        super.new(name);
    endfunction
    
    task body();
    
        ahb_seq_item tr;
    
        `uvm_info("XTP_LINK", "XTP_LINK: target_error_init", UVM_FULL)
        
        tr = ahb_seq_item::type_id::create("tr");
        
        start_item(tr);
        
        tr.HADDR = 32'h00000100;
        tr.HWDATA = 32'hA5A55A5A;
        tr.HWRITE = 1'b1;
        tr.HRESETn = 1'b1;
        tr.HTRANS = 2'b10; // NONSEQ
        tr.HSIZE = 3'b010; // WORD
        tr.HBURST = 3'b000; // SINGLE
        tr.HSEL = 1'b1;
        tr.HREADY_IN = 1'b1;
        tr.CURRENT_TEST = 33;
        tr.is_mid_reset = 1'b0;
        
        finish_item(tr);
    
    endtask 

endclass