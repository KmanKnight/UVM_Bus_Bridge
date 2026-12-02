// XTP 33
class target_error_init_test extends reg_base_test;

    `uvm_component_utils(target_error_init_test)
    
    function new(string name = "target_error_init_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    function void build_phase(uvm_phase phase);
    
        uvm_config_db#(int)::set(this, "env.m_p_agent.responder", "wait_states_min", 0);
        
        uvm_config_db#(int)::set(this, "env.m_p_agent.responder", "wait_states_max", 0);
        
        uvm_config_db#(bit)::set(this, "env.m_p_agent.responder", "inject_pslverr", 1'b1);
        
        super.build_phase(phase);
    
    endfunction
    
    task run_phase (uvm_phase phase);
    
        target_error_init_seq seq;
        reset_seq reset;
		
		phase.raise_objection(this);
		
		reset = reset_seq::type_id::create("initial_reset");
        reset.start(env.m_a_agent.sequencer);
        
        repeat(5000) begin
        
            write_register(env.reg_model.CTRL, 32'h00000079); // ENABLE = 1, ERR_INT_EN = 1, TIMEOUT_EN = 0
            
            // write error
            seq = target_error_init_seq::type_id::create("write_error");
            seq.transfer_addr = 32'h0000_0100;
            seq.transfer_write = 1'b1;
            seq.start(env.m_a_agent.sequencer);
            
            repeat (10) @(negedge vif.HCLK);
            
            seq = target_error_init_seq::type_id::create("read_error");
            seq.transfer_addr = 32'h0000_0104;
            seq.transfer_write = 1'b0;
            seq.start(env.m_a_agent.sequencer);
            
            repeat (10) @(negedge vif.HCLK);
            
            // set sof reset
            write_register(env.reg_model.CTRL, 32'h0000007B);
            
            repeat (10) @(negedge vif.HCLK);
            
            // generate another error
            write_register(env.reg_model.CTRL, 32'h00000079);
            
            seq = target_error_init_seq::type_id::create("before_hard_reset");
            seq.transfer_addr = 32'h0000_0108;
            seq.transfer_write = 1'b1;
            seq.start(env.m_a_agent.sequencer);
                    
            repeat (10) @(negedge vif.HCLK);
            
            // hard reset
            reset = reset_seq::type_id::create("final_reset");
            reset.start(env.m_a_agent.sequencer);
        
        end
        
        phase.drop_objection(this);
    
    endtask

endclass