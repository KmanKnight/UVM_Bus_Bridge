class fifo_agent extends uvm_agent;
    
    `uvm_component_utils(fifo_agent)
    
    fifo_driver driver;
    fifo_sequencer sequencer;
    fifo_monitor monitor;
    
    uvm_active_passive_enum is_active = UVM_ACTIVE;
    
    function new(string name = "fifo_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        monitor = fifo_monitor::type_id::create("monitor", this);
        
        if (is_active == UVM_ACTIVE) begin
            driver = fifo_driver::type_id::create("driver", this);
            sequencer = fifo_sequencer::type_id::create("sequencer", this);
        end
    endfunction
    
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        
        if (is_active == UVM_ACTIVE) begin
            driver.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction
    
endclass