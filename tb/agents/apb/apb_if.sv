interface apb_if (input PCLK);
    
    // signals
    
    // reset
    logic PRESETn;
    // responses from peripheral side
    logic [31:0] PRDATA;
    logic PREADY, PSLVERR;

    // apb request
    logic [31:0] PADDR;
    logic PSEL, PENABLE, PWRITE;
    logic [31:0] PWDATA;
    
    // clocking blocks
    clocking responder_cb @(posedge PCLK);
        default input #1step output #0;
        output PRDATA, PREADY, PSLVERR;
        input PADDR, PSEL, PENABLE, PWRITE, PWDATA;
    endclocking
	
	clocking monitor_cb @(posedge PCLK);
		default input #1step;
		input PRESETn, PADDR, PSEL, PENABLE, PWRITE, PWDATA, PRDATA, PREADY, PSLVERR;
	endclocking    
    
    modport RESPONDER_mp (clocking responder_cb, input PRESETn);
    modport MONITOR_mp (clocking monitor_cb);

endinterface
