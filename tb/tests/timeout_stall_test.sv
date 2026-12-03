// XTP 39
class timeout_stall_test extends reg_base_test;

    `uvm_component_utils(timeout_stall_test)
    
    function new(string name = "timeout_stall_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    function void build_phase(uvm_phase phase);
        
        uvm_config_db#(int)::set(this, "env.*", "wait_states_min", 64);
        
        uvm_config_db#(int)::set(this, "env.*", "wait_states_max", 64);
        
        uvm_config_db#(bit)::set(this, "env.*", "inject_pslverr", 0);
        
        super.build_phase(phase);

    endfunction
    
    task run_phase(uvm_phase phase);
        
        timeout_stall_seq seq;
        reset_seq reset;
		
		phase.raise_objection(this);
		
		reset = reset_seq::type_id::create("seq");
        reset.start(env.m_a_agent.sequencer);
//        wait_for_reset_release();
        
        repeat(5000) begin
        
        write_register(env.reg_model.CTRL, 32'h00000071);
        
        seq = timeout_stall_seq::type_id::create("seq");
        seq.start(env.m_a_agent.sequencer);
        end
        phase.drop_objection(this);
        
    endtask

endclass