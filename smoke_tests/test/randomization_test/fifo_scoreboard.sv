class fifo_scoreboard extends uvm_scoreboard;
    
    `uvm_component_utils(fifo_scoreboard)
    
    uvm_analysis_imp #(fifo_seq_item, fifo_scoreboard) ap_imp;
    
    bit [7:0] ref_mem [$];
    
    int wr_count;
    int rd_count;
    int err_count;
    
    function new(string name = "fifo_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        ap_imp = new("ap_imp", this);
    endfunction
    
    
    function void write(fifo_seq_item item);
        bit[7:0] expected_data;
        
        if (item.wr_en && !item.full) begin
            ref_mem.push_back(item.wr_data);
            wr_count++;
        end
        
        if (item.rd_en) begin
            if (ref_mem.size() > 0) begin
                expected_data = ref_mem.pop_front();
                rd_count++;

                if (expected_data !== item.rd_data) begin
                  `uvm_error("SCOREBOARD",
                    $sformatf("MISMATCH: expected=%0h actual=%0h", expected_data, item.rd_data))
                err_count++;
                end
            end
        end
    endfunction
    
    
    function void report_phase(uvm_phase phase);
        `uvm_info("SCOREBOARD", $sformatf("Writes=%0d Reads=%0d Errors=%0d", wr_count, rd_count, err_count), UVM_LOW)
    endfunction
      
endclass