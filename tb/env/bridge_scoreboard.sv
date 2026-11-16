import uvm_pkg::*; 

class bridge_scoreboard extends uvm_component;
	`uvm_component_utils(bridge_scoreboard)
	
	// FIFOs for APB side
	uvm_tlm_analysis_fifo #(apb_seq_item) apb_actual_fifo;
	uvm_tlm_analysis_fifo #(apb_seq_item) apb_expected_fifo;
	
    // New FIFOs for AHB side
    uvm_tlm_analysis_fifo #(ahb_seq_item) ahb_actual_fifo;
    uvm_tlm_analysis_fifo #(ahb_seq_item) ahb_expected_fifo;
    
	function new(string name, uvm_component parent);
	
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
		
//		    `uvm_info("ENTERED APB CHECK", $sformatf("expected data:%h actual:%h", exp_tr.addr, act_tr.addr), UVM_LOW)
//			if (!act_tr.compare(exp_tr))
//                `uvm_error("APB Scoreboard", $sformatf("MISMATCH APB side:\nExpected:\n%s\nActual:\n%s", exp_tr.sprint(), act_tr.sprint()))
           if ((act_tr.addr  != exp_tr.addr) ||
                (act_tr.write != exp_tr.write) ||
                (act_tr.sel   != exp_tr.sel) ||
                (act_tr.enable != exp_tr.enable) ||
                (exp_tr.write && (act_tr.wdata != exp_tr.wdata)))// ||
//                (!exp_tr.write && (act_tr.rdata != exp_tr.rdata))) 
                begin
            
                `uvm_error("APB_SCOREBOARD",
                    $sformatf("MISMATCH:\nExpected:\n%s\nActual:\n%s",
                              exp_tr.sprint(), act_tr.sprint()))

			end
        end
        
        forever begin
		
		    ahb_seq_item act_tr;
		    ahb_seq_item exp_tr;
		    bit saw_stall;
		    
			ahb_expected_fifo.get(exp_tr);
                        
            saw_stall = 0;
            
            do begin
                ahb_actual_fifo.get(act_tr);
                if (!act_tr.HRESETn) begin
                    saw_stall = 0;
                    continue;
                end
                
                if (!act_tr.HREADY_OUT)
                    saw_stall = 1;
            end while (!(saw_stall && act_tr.HREADY_OUT));
            
//            `uvm_info("ENTERED AHB CHECK", "", UVM_LOW)
       
             if ((act_tr.HREADY_OUT != exp_tr.HREADY_OUT) ||
                (act_tr.HRESP      != exp_tr.HRESP) ||
                (act_tr.HRDATA     != exp_tr.HRDATA)) begin
            
                `uvm_error("AHB Scoreboard",
                    $sformatf(
                        "MISMATCH: Expected READY=%b RESP=%b DATA=%h | Actual READY=%b RESP=%b DATA=%h ADDR=%h",
                        exp_tr.HREADY_OUT,
                        exp_tr.HRESP,
                        exp_tr.HRDATA,
                        act_tr.HREADY_OUT,
                        act_tr.HRESP,
                        act_tr.HRDATA,
                        act_tr.HADDR
                    ))

//                   `uvm_error("AHB Scoreboard",
//                        $sformatf({
//                 "AHB mismatch: \n",
//                 "[AHB]          EXPECTED   ACTUAL\n",
//                 "--------------------------------\n",
//                 "HRDATA           %0h        %0h\n",
//                 "HRESP            %0b        %0b\n",
//                 "HREADY_OUT       %0b        %0b\n",
//                 "--------------------------------\n"
//                 },
//                     exp_tr.HRDATA, act_tr.HRDATA,
//                     exp_tr.HRESP, act_tr.HRESP,
//                     exp_tr.HREADY_OUT, act_tr.HREADY_OUT
//                  ))


               end
            
            
        end
        
		join_none // combines the processes
	endtask
	
endclass
		