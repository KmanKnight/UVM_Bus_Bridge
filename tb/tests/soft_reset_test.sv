// This test covers XTP 8

class soft_reset_test extends reg_base_test;

    `uvm_component_utils(soft_reset_test)
    
    function new (string name = "soft_reset_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    task run_phase(uvm_phase phase);
        
        soft_reset_seq seq;
        uvm_report_server reports;
        int errors_before;
        reset_seq reset;
		
		phase.raise_objection(this);
		
		reset = reset_seq::type_id::create("seq");
        reset.start(env.m_a_agent.sequencer);
        
        repeat(5000) begin
        fork
        
            begin
                #100us;
                `uvm_fatal("XTP8_TIMEOUT", "soft_reset_test timed out")
            end
            
            begin
//                wait_for_reset_release();
                env.reg_model.reset();
                
                reports = uvm_report_server::get_server();
                errors_before = reports.get_severity_count(UVM_ERROR);
                
                write_register(env.reg_model.CTRL, 32'h00000029);
                check_register(env.reg_model.CTRL, 32'h00000029);
                
                seq = soft_reset_seq::type_id::create("seq");
                seq.start(env.m_a_agent.sequencer);
                
                @(negedge vif.HCLK);
                
                check_register(env.reg_model.STATUS, 32'h00000091);
                check_register(env.reg_model.ERROR_ADDR, 32'h00001000);
                check_register(env.reg_model.ERROR_INFO, 32'h00000005);
                
                if (reports.get_severity_count(UVM_ERROR) > errors_before) begin
                    `uvm_warning("XTP8_SETUP", "Errors during setup")
                end
                
                write_register(env.reg_model.CTRL, 32'h0000002B);
                write_register(env.reg_model.STATUS, 32'h000000F0);
                
                repeat (2) @(negedge vif.HCLK);
                
                check_register(env.reg_model.CTRL, 32'h00000029);
                check_register(env.reg_model.STATUS, 32'h00000001);
                check_register(env.reg_model.ERROR_ADDR, 32'h00000000);
                check_register(env.reg_model.ERROR_INFO, 32'h00000000);
            
            end
        join_any
        
        disable fork;
        end
        phase.drop_objection(this);
    endtask 
    
endclass