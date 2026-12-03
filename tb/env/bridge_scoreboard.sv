import uvm_pkg::*; 

class bridge_scoreboard extends uvm_component;
	`uvm_component_utils(bridge_scoreboard)
	
	// FIFOs for APB side
	uvm_tlm_analysis_fifo #(apb_seq_item) apb_actual_fifo;
	uvm_tlm_analysis_fifo #(apb_seq_item) apb_expected_fifo;
	
    // New FIFOs for AHB side
    uvm_tlm_analysis_fifo #(ahb_seq_item) ahb_actual_fifo;
    uvm_tlm_analysis_fifo #(ahb_seq_item) ahb_expected_fifo;
    
    virtual ahb_if ahb_vif;

    int reset_number = 0;
    
	function new(string name, uvm_component parent);
	
		super.new(name, parent);
		apb_expected_fifo = new("apb_expected_fifo", this);
		apb_actual_fifo = new("apb_actual_fifo", this);
		ahb_expected_fifo = new("ahb_expected_fifo", this);
		ahb_actual_fifo = new("ahb_actual_fifo", this);
		
	endfunction
	
	function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    
        if (!uvm_config_db#(virtual ahb_if)::get(
            this, "", "ahb_vif", ahb_vif
        ))
            `uvm_fatal("SB_VIF", "AHB interface not found")
    
    endfunction
	
	function void handle_reset();
    
        // Mark all pending comparisons 
        reset_number++;
    
        // Discard transactions from before reset
        apb_expected_fifo.flush();
        apb_actual_fifo.flush();
    
        ahb_expected_fifo.flush();
        ahb_actual_fifo.flush();
    
    endfunction
		
virtual task run_phase(uvm_phase phase);

    super.run_phase(phase);

    fork

        //////////////////////////////////////////////////////
        // APB Scoreboard
        //////////////////////////////////////////////////////
        begin
            apb_seq_item act_tr;
            apb_seq_item exp_tr;
            int current_reset;

            forever begin

                wait (ahb_vif.HRESETn === 1'b1);
                current_reset = reset_number;

                // Wait for expected APB transaction
                while (!apb_expected_fifo.try_get(exp_tr)) begin
                    @(negedge ahb_vif.HCLK);

                    if (current_reset != reset_number ||
                        ahb_vif.HRESETn !== 1'b1)
                        break;
                end

                if (current_reset != reset_number ||
                    ahb_vif.HRESETn !== 1'b1)
                    continue;

                // Wait for actual APB transaction
                while (!apb_actual_fifo.try_get(act_tr)) begin
                    @(negedge ahb_vif.HCLK);

                    if (current_reset != reset_number ||
                        ahb_vif.HRESETn !== 1'b1)
                        break;
                end

                if (current_reset != reset_number ||
                    ahb_vif.HRESETn !== 1'b1)
                    continue;

                // Original APB comparison
                if ((act_tr.addr   !== exp_tr.addr) ||
                    (act_tr.write  !== exp_tr.write) ||
                    (act_tr.sel    !== exp_tr.sel) ||
                    (act_tr.enable !== exp_tr.enable) ||
                    (exp_tr.write &&
                     (act_tr.wdata !== exp_tr.wdata))) begin

                    `uvm_error("APB_SCOREBOARD",
                        $sformatf(
                            "MISMATCH:\nExpected:\n%s\nActual:\n%s",
                            exp_tr.sprint(),
                            act_tr.sprint()
                        ))
                end

            end
        end

        //////////////////////////////////////////////////////
        // AHB Scoreboard
        //////////////////////////////////////////////////////
        begin
            ahb_seq_item act_tr;
            ahb_seq_item exp_tr;

            bit saw_stall;
            bit completed;
            int unsigned current_reset;

            forever begin

                wait (ahb_vif.HRESETn === 1'b1);
                current_reset = reset_number;

                // Wait for expected AHB transaction
                while (!ahb_expected_fifo.try_get(exp_tr)) begin
                    @(negedge ahb_vif.HCLK);

                    if (current_reset != reset_number ||
                        ahb_vif.HRESETn !== 1'b1)
                        break;
                end

                if (current_reset != reset_number ||
                    ahb_vif.HRESETn !== 1'b1)
                    continue;

                saw_stall = 0;
                completed = 0;

                // Wait for the AHB response
                while (!completed) begin

                    if (current_reset != reset_number ||
                        ahb_vif.HRESETn !== 1'b1)
                        break;

                    if (ahb_actual_fifo.try_get(act_tr)) begin

                        if (!act_tr.HRESETn)
                            continue;

                        if (!act_tr.HREADY_OUT)
                            saw_stall = 1;

                        if (saw_stall && act_tr.HREADY_OUT)
                            completed = 1;

                    end
                    else begin
                        @(negedge ahb_vif.HCLK);
                    end

                end

                // Reset interrupted the comparison
                if (current_reset != reset_number ||
                    ahb_vif.HRESETn !== 1'b1 ||
                    !completed)
                    continue;

                // AHB comparison
                if ((act_tr.HREADY_OUT !== exp_tr.HREADY_OUT) ||
                    (act_tr.HRESP      !== exp_tr.HRESP) ||
                    (act_tr.HRDATA     !== exp_tr.HRDATA)) begin

                    `uvm_error("AHB_SCOREBOARD",
                        $sformatf(
                            {"MISMATCH: Expected READY=%b RESP=%b DATA=%h ",
                             "| Actual READY=%b RESP=%b DATA=%h ADDR=%h"},
                            exp_tr.HREADY_OUT,
                            exp_tr.HRESP,
                            exp_tr.HRDATA,
                            act_tr.HREADY_OUT,
                            act_tr.HRESP,
                            act_tr.HRDATA,
                            act_tr.HADDR
                        ))
                end

            end
        end


        //////////////////////////////////////////////////////
        // Reset Handler
        //////////////////////////////////////////////////////
        begin

            // Handle simulation starting with reset asserted
            if (ahb_vif.HRESETn === 1'b0)
                handle_reset();

            forever begin
                @(negedge ahb_vif.HRESETn);
                handle_reset();
            end

        end

    join

endtask
	
endclass