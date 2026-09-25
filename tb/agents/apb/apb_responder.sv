// initial stub responder
// no configurable wait states or error inject yet

class apb_responder extends uvm_component;

    `uvm_component_utils(apb_responder)

    virtual apb_if vif;
    
    function new(string name = "apb_responder", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("APB_RESPONDER", "APB responder interface not configured")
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
                vif.responder_cb.PSLVERR <= 1'b0;
            end
            
            else begin
                vif.responder_cb.PREADY <= 1'b0;
                vif.responder_cb.PSLVERR <= 1'b0;
            end
            
        end
        
    endtask

endclass