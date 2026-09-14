class fifo_scoreboard extends uvm_scoreboard;
    
    `uvm_component_utils(fifo_scoreboard)
    
    uvm_analysis_imp #(fifo_seq_item, fifo_scoreboard) ap_imp;
    
    bit [7:0] ref_mem [$];
    
    int wr_count;
    int rd_count;
    int total_wr;
    int total_rd;
    int total_items;
    int err_count;
    
    function new(string name = "fifo_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        ap_imp = new("ap_imp", this);
    endfunction
    
    
    function void write(fifo_seq_item item);
        bit[7:0] expected_data;
        
        total_items++;
        if (item.wr_en && !item.full) begin
            ref_mem.push_back(item.wr_data);
            total_wr++;
            wr_count++;
        end else if (item.wr_en) begin
            total_wr++;
        end
        
        if (item.rd_en) begin
            total_rd++;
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
        `uvm_info("SCOREBOARD", $sformatf("\n\*\*\*\*REPORT\*\*\*\*\n\n Seed=%0d\n Items=%0d\n Writes=%0d\n Reads=%0d\n Total_Writes=%0d\n Total_Reads=%0d\n Errors=%0d\n\n", $get_initial_random_seed(), total_items, wr_count, rd_count, total_wr, total_rd, err_count), UVM_LOW)
    endfunction
      
endclass