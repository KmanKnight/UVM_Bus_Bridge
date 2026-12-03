class bridge_env extends uvm_env;

	`uvm_component_utils(bridge_env)
	
	function new (string name, uvm_component parent);
		super.new(name,parent);
	endfunction
	
	apb_agent					 m_p_agent;			 // passive agent
	ahb_agent					 m_a_agent;			 // active agent
	bridge_scoreboard			 m_scoreboard;
	bridge_reference_model		 m_reference_model;
	bridge_coverage              m_coverage;
	bridge_reg_block             reg_model;
	ahb_reg_adapter              reg_adapter;
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		m_a_agent = 	ahb_agent::type_id::create("m_a_agent", this);
		m_p_agent =		apb_agent::type_id::create("m_p_agent", this);
		m_scoreboard =	bridge_scoreboard::type_id::create("m_scoreboard", this);
		m_reference_model = bridge_reference_model::type_id::create("m_reference_model", this);
		m_coverage = bridge_coverage::type_id::create("m_coverage", this);
		reg_model = bridge_reg_block::type_id::create("reg_model", this);
		reg_model.build();
		reg_model.reset();
		reg_adapter = ahb_reg_adapter::type_id::create("reg_adapter", this);
	
	endfunction
	
	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		
		m_a_agent.monitor.ap.connect(m_reference_model.ahb_in);
		m_p_agent.monitor.ap.connect(m_reference_model.apb_in);

		m_p_agent.monitor.ap.connect(m_coverage.apb_fifo.analysis_export);
        m_a_agent.monitor.ap.connect(m_coverage.ahb_fifo.analysis_export);
		
		m_p_agent.monitor.ap.connect(m_scoreboard.apb_actual_fifo.analysis_export);
		m_reference_model.apb_expected_out.connect(m_scoreboard.apb_expected_fifo.analysis_export);
		
	    m_a_agent.monitor.ap.connect(m_scoreboard.ahb_actual_fifo.analysis_export);
		m_reference_model.ahb_expected_out.connect(m_scoreboard.ahb_expected_fifo.analysis_export);

        m_reference_model.ral_model = reg_model;
        
        reg_model.default_map.set_sequencer(m_a_agent.sequencer, reg_adapter);
        reg_model.default_map.set_auto_predict(1);
        	
	endfunction

endclass