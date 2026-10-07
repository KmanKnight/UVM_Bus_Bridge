// zero wait state responder with error injection
// wait state settings are not yet applied
// reads return 0 and writes are not stored for now

class apb_responder extends uvm_component;

    `uvm_component_utils(apb_responder)

    virtual apb_if vif;
	
	int wait_states_min = 0, wait_states_max = 0;
	bit inject_pslverr = 0;
	int temp_mem = 0;
	int cont = 0;
    
    function new(string name = "apb_responder", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
		
        if(!uvm_config_db#(virtual apb_if)::get(this, "", "apb_vif", vif)) begin
            `uvm_fatal("APB_RESPONDER", "APB responder interface not configured")
        end
		
		void'(uvm_config_db#(int)::get(this,"","wait_states_min",wait_states_min));
		void'(uvm_config_db#(int)::get(this,"","wait_states_max",wait_states_max));
		void'(uvm_config_db#(bit)::get(this,"","inject_pslverr",inject_pslverr));
		
		if(wait_states_min < 0 || wait_states_max < wait_states_min) begin
			`uvm_fatal("APB CONFIG", "wait_states_max < wait_states_min")
		end
		
    endfunction
    
    // run phase
    task run_phase(uvm_phase phase);
        vif.responder_cb.PREADY <= 1'b0;
        vif.responder_cb.PSLVERR <= 1'b0;
        vif.responder_cb.PRDATA <= 0;
        
        forever begin
            @(vif.responder_cb);
            
            if (vif.PRESETn !== 1'b1) begin
                vif.responder_cb.PREADY <= 1'b0;
                vif.responder_cb.PSLVERR <= 1'b0;
                vif.responder_cb.PRDATA <= 0;
            end
        
            else if (vif.responder_cb.PSEL && !vif.responder_cb.PENABLE) begin
                vif.responder_cb.PREADY <= 1'b1;
                vif.responder_cb.PSLVERR <= inject_pslverr;
            end
            // --Ks
            
            else if (vif.responder_cb.PSEL && vif.responder_cb.PENABLE) begin
                if (cont) begin
                    vif.responder_cb.PREADY <= 1'b1;
                    vif.responder_cb.PSLVERR <= 0;
                    cont = 0;
                end else begin
                    cont = 1;
                    if (vif.responder_cb.PWRITE) begin
                        temp_mem <= vif.responder_cb.PWDATA;
                    end
                end
            end
            
            // --Ks END
            else begin
                vif.responder_cb.PREADY <= 1'b0;
                vif.responder_cb.PSLVERR <= 1'b0;
            end
            
        end
        
    endtask

endclass