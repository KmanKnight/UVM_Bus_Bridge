// apb responder with wait states and error injection

class apb_responder extends uvm_component;

    `uvm_component_utils(apb_responder)

    virtual apb_if vif;
	
	int wait_states_min = 0, wait_states_max = 0;
	bit inject_pslverr = 0;
	int temp_mem = 0;
	
	// memory
	logic [31:0] mem[bit[31:0]];
	
	// int cont = 0;
    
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
	
	// returns 0 for unwritten adresses
	function logic [31:0] read_memory(bit[31:0] addr);
		if (mem.exists(addr)) begin
			return mem[addr];
		end
		
		return 32'b0;
		
	endfunction
    
    // run phase
    task run_phase(uvm_phase phase);
		int waits_remaining = 0;
		bit pending = 0;
		bit ready_driven = 0;
		
        vif.responder_cb.PREADY <= 1'b0;
        vif.responder_cb.PSLVERR <= 1'b0;
        vif.responder_cb.PRDATA <= 32'b0;
        
        forever begin
            @(vif.responder_cb);
            
            if (vif.responder_cb.PRESETn !== 1'b1) begin
				pending = 0;
				ready_driven = 0;
				waits_remaining = 0;
				// mem.delete();
				
                vif.responder_cb.PREADY <= 1'b0;
                vif.responder_cb.PSLVERR <= 1'b0;
                vif.responder_cb.PRDATA <= 32'b0;
            end
        
			// Idle
			else if (vif.responder_cb.PSEL !== 1'b1) begin
				pending = 0;
				ready_driven = 0;
				waits_remaining = 0;
				
				vif.responder_cb.PREADY <= 1'b0;
				vif.responder_cb.PSLVERR <=1'b0;
			end
			
			// Setup
			else if (vif.responder_cb.PSEL === 1'b1 && vif.responder_cb.PENABLE === 1'b0) begin
				
				waits_remaining = $urandom_range(wait_states_max, wait_states_min);
				
				pending = 1;
				
				if (waits_remaining == 0) begin
					ready_driven = 1'b1;
				end else begin
					ready_driven = 1'b0;
				end
				
				if (!vif.responder_cb.PWRITE) begin
					vif.responder_cb.PRDATA <= read_memory(vif.responder_cb.PADDR);
				end else begin
					vif.responder_cb.PRDATA <= 32'b0;
				end
				
				vif.responder_cb.PREADY <= ready_driven;
				vif.responder_cb.PSLVERR <= ready_driven && inject_pslverr;	
			end
			
			// Active
			else if (vif.responder_cb.PSEL === 1'b1 && vif.responder_cb.PENABLE === 1'b1 && pending) begin
				
				if (ready_driven) begin
					
					if (vif.responder_cb.PWRITE === 1'b1 && !inject_pslverr) begin
						mem[vif.responder_cb.PADDR] = vif.responder_cb.PWDATA;
					end
					
					pending = 0;
					ready_driven = 0;
					
					vif.responder_cb.PREADY <= 1'b0;
					vif.responder_cb.PSLVERR <= 1'b0;
					
				end
				
				else begin
					
					waits_remaining--;
					
					if (waits_remaining == 0) begin
						ready_driven = 1;
						
						vif.responder_cb.PREADY <= 1'b1;
						vif.responder_cb.PSLVERR <= inject_pslverr;
					end
					
					else begin
						vif.responder_cb.PREADY <= 1'b0;
						vif.responder_cb.PSLVERR <= 1'b0;
					end
					
				end
				
			end
			
            // --Ks
            // else if (vif.responder_cb.PSEL && vif.responder_cb.PENABLE) begin
            //    if (cont) begin
            //        vif.responder_cb.PREADY <= 1'b1;
            //        vif.responder_cb.PSLVERR <= 0;
            //        cont = 0;
            //    end else begin
            //        cont = 1;
            //        if (vif.responder_cb.PWRITE) begin
            //            temp_mem <= vif.responder_cb.PWDATA;
            //        end
            //    end
            // end
            // --Ks END
			
            else begin
                vif.responder_cb.PREADY <= 1'b0;
                vif.responder_cb.PSLVERR <= 1'b0;
            end
            
        end
        
    endtask

endclass