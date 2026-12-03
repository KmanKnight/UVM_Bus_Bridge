// XTP 22
class stall_transfer_seq extends base_seq;

    `uvm_object_utils(stall_transfer_seq)
    
    function new(string name = "stall_transfer_seq");
        super.new(name);
    endfunction
    
    task body();
    
        ahb_seq_item tr;
        
        `uvm_info("XTP_LINK", "XTP_LINK: stall_transfer", UVM_LOW)
        
        for (int beat = 0; beat < 4; beat++) begin
        
            tr = ahb_seq_item::type_id::create($sformatf("beat_%0d", beat));
            
            start_item(tr);
            
            tr.HADDR = 32'h00000100 + (4 * beat);
            tr.HWDATA = 32'hA5A50000 + beat;
            tr.HWRITE = 1'b1;
            tr.HSIZE = 3'b010;
            tr.HBURST = 3'b001;
            tr.HSEL = 1'b1;
            tr.HREADY_IN =  1'b1;
            tr.HRESETn = 1'b1;
            tr.CURRENT_TEST = 22;
            tr.is_mid_reset = 1'b0;
            
            if (beat == 0)
                tr.HTRANS = 2'b10; // nonseq
            else
                tr.HTRANS = 2'b11; // seq
        
            finish_item(tr);
            if (beat == 3) idle_item();
        
        end 
    
    endtask 

endclass