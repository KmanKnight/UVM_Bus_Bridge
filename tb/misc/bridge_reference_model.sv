class bridge_reference_model extends uvm_component;

	`uvm_component_utils(bridge_reference_model)
	
	uvm_analysis_imp#(ahb_seq_item, bridge_reference_model) ahb_in;
	//uvm_analysis_port#(apb_seq_item) apb_expected_out;
	
	function new(string name, uvm_scoreboard parent);
		super.new(name, parent);
		ahb_in = new("ahb_fifo", this);
		apb_expected_out = new("apb_fifo", this);
	endfunction


	virtual function void write(ahb_seq_item tr)
	
		apb_seq_item exp_tr = apb_data::type_id::create("exp_tr");
		
		
		//Appendix A + CL stuff specs
		
		
		apb_expected_out.write(exp_tr);
	
	
	endfunction

endclass