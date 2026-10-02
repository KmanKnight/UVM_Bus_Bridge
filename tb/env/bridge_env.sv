class bridge_env extends uvm_env;

	`uvm_component_utils(bridge_env)
	
	function new (string name, uvm_component parent);
		super.new(name,parent);
	endfunction
	
	//apb_agent					 m_p_agent;			 // passive agent
	ahb_agent					 m_a_agent;			 // active agent
	//bridge_scoreboard			 m_scoreboard;
	//bridge_reference_model		 m_reference_model;
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		m_a_agent = 	ahb_agent::type_id::create("m_a_agent", this);
		//m_p_agent =		reg_agent::type_id::create("m_p_agent", this);
		//m_scoreboard =	bridge_scoreboard::type_id::create("m_scoreboard", this);
		//m_reference_model = reg_agent::type_id::create("m_reference_model", this);
	
	endfunction
	
	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		
		//m_a_agent.monitor.ap.connect(m_reference_model.ahb_in);
		//m_p_agent.monitor.ap.connect(m_scoreboard.apb_actual_fifo.analyis_export);
		//m_reference_model.monitor.ap.connect(m_scoreboard.expected_fifo.analyis_export);
		
	
	endfunction

endclass