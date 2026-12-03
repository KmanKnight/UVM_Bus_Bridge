// sequence for XTP 34

class timeout_error_init_seq extends uvm_sequence #(ahb_seq_item);

    `uvm_object_utils(timeout_error_init_seq)
    
    bit [31:0] transfer_addr = 32'h0000_0100;
    bit transfer_write = 1'b1;
    
    function new(string name = "timeout_error_init_seq");
        super.new(name);
    endfunction
    
    task body();
        
        ahb_seq_item tr;
        
        tr = ahb_seq_item::type_id::create("tr");
        
        start_item(tr);
        
        tr.HADDR = transfer_addr;
        tr.HWDATA = 32'hA5A5_5A5A;
        tr.HWRITE = transfer_write;
        tr.HRESETn = 1'b1;
        tr.HTRANS = 2'b10; // NONSEQ
        tr.HSIZE = 3'b010; // WORD
        tr.HBURST = 3'b000; // SINGLE
        tr.HSEL = 1'b1;
        tr.HREADY_IN = 1'b1;
        tr.CURRENT_TEST = 34;
        tr.is_mid_reset = 1'b0;
        tr.multi_trans = 1'b0;
        tr.is_soft_reset_mid_transfer = 1'b0;
        
        finish_item(tr);
        
        tr = ahb_seq_item::type_id::create("idle");
        start_item(tr);
        
        tr.HRESETn = 1'b1;
        tr.HSEL = 1'b1;
        tr.HREADY_IN = 1'b1;
        tr.HTRANS = 2'b00;
        tr.HWRITE = 1'b0;
        tr.HADDR = 0;
        tr.HWDATA = 0;
        tr.HSIZE = 3'b010;
        tr.HBURST = 3'b000;
        tr.CURRENT_TEST = 34;
        tr.multi_trans = 1'b0;
        tr.is_mid_reset = 1'b0;
        tr.is_soft_reset_mid_transfer = 1'b0;

    finish_item(tr);
        
    endtask 
    
endclass