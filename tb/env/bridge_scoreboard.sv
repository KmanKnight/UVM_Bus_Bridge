`include "uvm_macros.svh"

class bridge_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(bridge_scoreboard)
	
	// FIFOs for APB side
	uvm_tlm_analysis_fifo #(apb_seq_item) apb_actual_fifo;
	uvm_tlm_analysis_fifo #(apb_seq_item) apb_expected_fifo;
	
    // New FIFOs for AHB side
    uvm_tlm_analysis_fifo #(ahb_seq_item) ahb_actual_fifo;
    uvm_tlm_analysis_fifo #(ahb_seq_item) ahb_expected_fifo;
    
	function new(string name, uvm_scoreboard parent);
	
		super.new(name, parent);
		apb_expected_fifo = new("apb_expected_fifo", this);
		apb_actual_fifo = new("apb_actual_fifo", this);
		ahb_expected_fifo = new("ahb_expected_fifo", this);
		ahb_actual_fifo = new("ahb_actual_fifo", this);
		
	endfunction
		
	virtual task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		
		fork // run both the ahb and apb expected vs actual
		
		forever begin
		
		    apb_seq_item act_tr;
		    apb_seq_item exp_tr;
		    
			apb_expected_fifo.get(exp_tr);
			apb_actual_fifo.get(act_tr);
		
			if(!act_tr.compare(exp_tr))begin
				`uvm_error("Scoreboard", $sformatf("MISMATCH APB side: Expected %0h, Actual %0h", exp_tr.value, act_tr.value))
			end
			
        end
        
        forever begin
		
		    ahb_seq_item act_tr;
		    ahb_seq_item exp_tr;
		    
			ahb_expected_fifo.get(exp_tr);
			ahb_actual_fifo.get(act_tr);
		
			if(!act_tr.compare(exp_tr))begin
				`uvm_error("Scoreboard", $sformatf("MISMATCH AHB side: Expected %0h, Actual %0h", exp_tr.value, act_tr.value))
			end
			
        end
        
		join_none // combines the processes
	endtask
	
endclass
		