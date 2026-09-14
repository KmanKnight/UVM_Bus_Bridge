class fifo_driver extends uvm_driver #(fifo_seq_item);

    `uvm_component_utils(fifo_driver)
    
    virtual fifo_if vif;
    
    function new(string name = "fifo_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fifo_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRIVER", "Failed to get vif from config_db")
    endfunction
    
    task run_phase(uvm_phase phase);
        reset_dut();
        forever begin
            seq_item_port.get_next_item(req);
            drive_transfer(req);
            seq_item_port.item_done();
        end
    endtask
    
    task reset_dut();
        vif.rst_n <= 0;
        repeat (3) @(posedge vif.clk)
        vif.rst_n <=1;
    endtask
    
    task drive_transfer(fifo_seq_item item);
        @(vif.cb);
        vif.cb.wr_en <= item.wr_en;
        vif.cb.rd_en <= item.rd_en;
        vif.cb.wr_data <= item.wr_data;
    endtask
    
endclass