class soft_reset_seq extends uvm_sequence #(ahb_seq_item);

    `uvm_object_utils(soft_reset_seq)

    function new (string name = "soft_reset_seq");
        super.new(name);
    endfunction
    
    task body();
        ahb_seq_item tr;
        
        tr = ahb_seq_item::type_id::create("tr");
        
        start_item(tr);
        
        tr.HRESETn = 1'b1;
        tr.HSEL = 1'b1;
        tr.HREADY_IN = 1'b1;
        tr.HTRANS = 2'b10;
        tr.HSIZE = 3'b010;
        tr.HBURST = 3'b000;
        tr.HWRITE = 1'b1;
        tr.HADDR = 32'h00001000; // invalid address since the valid range is up to 0x0000_0FFF
        tr.HWDATA = 32'hA5A5A5A5;
        
        finish_item(tr);
        
        if (tr.HRESP !== 1'b1) begin
            `uvm_fatal("XTP8_SETUP", $sformatf("Invalid address write expected HRESP=1, got %b", tr.HRESP))
        end 
        
    endtask 
    
endclass 