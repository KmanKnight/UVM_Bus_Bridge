// stimulus for XTP 34

class timeout_error_init_test extends reg_base_test;

    `uvm_component_utils(timeout_error_init_test)
    
    function new(string name = "timeout_error_init_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    function void build_phase(uvm_phase phase);
    
        uvm_config_db#(int)::set(this, "env.m_p_agent.responder", "wait_states_min", 8);
        
         uvm_config_db#(int)::set(this, "env.m_p_agent.responder", "wait_states_max", 8);
        
        uvm_config_db#(bit)::set(this, "env.m_p_agent.responder", "inject_pslverr", 1'b0);
        
        super.build_phase(phase);
    
    endfunction 
    
    task run_phase(uvm_phase phase);
    
        timeout_error_init_seq seq;
        reset_seq reset;
		
		phase.raise_objection(this);
		
		// initial reset
		reset = reset_seq::type_id::create("initial_reset");
        reset.start(env.m_a_agent.sequencer);
        
        // repeat(5000) begin
        
            // enable timeout with TIMEOUT_VAL = 0
            write_register(env.reg_model.CTRL, 32'h00000089);
            
            seq = timeout_error_init_seq::type_id::create("write_timeout");
            seq.transfer_addr = 32'h0000_0100;
            seq.transfer_write = 1'b1;
            seq.start(env.m_a_agent.sequencer);
            
            repeat(10) @(negedge vif.HCLK);
            
            seq = timeout_error_init_seq::type_id::create("read_timeout");
            seq.transfer_addr = 32'h0000_0004;
            seq.transfer_write = 1'b0;
            seq.start(env.m_a_agent.sequencer);
            
            repeat(10) @(negedge vif.HCLK);
            
            // soft reset
            write_register(env.reg_model.CTRL, 32'h0000_008B);
            
            repeat (10) @(negedge vif.HCLK);
            
            // generate another timeout
            write_register(env.reg_model.CTRL, 32'h0000_0089);
            
            seq = timeout_error_init_seq::type_id::create("before_hard_reset");
            seq.transfer_addr = 32'h0000_0108;
            seq.transfer_write = 1'b1;
            seq.start(env.m_a_agent.sequencer);
            
            repeat (10) @(negedge vif.HCLK);
            
            reset = reset_seq::type_id::create("final_reset");
            reset.start(env.m_a_agent.sequencer);
            
            repeat (10) @(negedge vif.HCLK);
        
        // end
        
        phase.drop_objection(this);
    
    endtask 

endclass