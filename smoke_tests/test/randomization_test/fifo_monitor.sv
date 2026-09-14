class fifo_monitor extends uvm_monitor;

    `uvm_component_utils(fifo_monitor)
    
    virtual fifo_if vif;
    
    uvm_analysis_port #(fifo_seq_item) ap;
    
    function new(string name = "fifo_monitor", uvm_component parent = null);
        super.new(name,parent);
        ap = new("ap", this);
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fifo_if)::get(this, "", "vif", vif))
            `uvm_fatal("MONITOR", "Failed to get vif from config_db")
    endfunction
    
    task run_phase(uvm_phase phase);
        fork
            sample_writes();
            sample_reads();
        join
    endtask
    
    task sample_writes();
        fifo_seq_item item;
        forever begin
            @(posedge vif.clk);
            if (vif.rst_n && vif.wr_en) begin
                item = fifo_seq_item::type_id::create("item");
                item.wr_en   = 1;
                item.rd_en   = 0;
                item.wr_data = vif.wr_data;
                item.full    = vif.full;
                item.empty   = vif.empty;
                ap.write(item);
            end
        end
    endtask
    
    task sample_reads();
        fifo_seq_item item;
        bit pending_rd;
        forever begin
            @(posedge vif.clk);
            if (!vif.rst_n) 
                pending_rd = 0;
            else begin
                if (pending_rd) begin
                    item = fifo_seq_item::type_id::create("item");
                    item.wr_en   = 0;
                    item.rd_en   = 1;
                    item.rd_data = vif.rd_data;
                    item.full    = vif.full;
                    item.empty   = vif.empty;
                    ap.write(item);
                    pending_rd = 0;
                end
                
                if (vif.rd_en && !vif.empty)
                    pending_rd = 1;
                end
            end
    endtask
  
endclass