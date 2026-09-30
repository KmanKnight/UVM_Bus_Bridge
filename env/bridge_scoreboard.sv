
class bridge_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(bridge_scoreboard)
	
	uvm_tlm_analysis_fifo #(apb_seq_item) apb_actual_fifo;
	uvm_tlm_analysis_fifo #(ahb_seq_item) apb_expected_fifo;
	
	function new(string name, uvm_scoreboard parent);
		super.new(name, parent);
		apb_expected_fifo = new("apb_expected_fifo", this);
		apb_actual_fifo = new("apb_actual_fifo", this);
	endfunction
	
	virtual function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		m_a_agent.monitor.ap.connect(m_scoreboard.apb_expected_fifo);
		m_p_agent.monitor.ap.connect(m_scoreboard.apb_actual_fifo);
	endfunction
	
	virtual task run_phase(uvm_phase phase);
		super.run_phase(phase);
		
		apb_seq_item act_tr;
		ahb_seq_item exp_tr;
		
		forever begin
		
			apb_expected_fifo.get(exp.tr);
			apb_actual_fifo.get(act_tr);
		
			if(!act_tr.compare(exp_tr))begin
				`uvm_error("Scoreboard", $sformatf("MISMATCH: Expected %0h, Actual %0h", exp_tr.value, act_tr.value))
			end

		
	endtask
	
endclass
		