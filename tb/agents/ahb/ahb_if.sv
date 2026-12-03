interface ahb_if (input logic HCLK);
	//INPUTS
	logic 		 HRESETn, HWRITE, HSEL, HREADY_IN;
	logic [1:0]  HTRANS;
	logic [2:0]  HSIZE, HBURST;
	logic [31:0] HADDR, HWDATA;
	//OUTPUTS
	logic		 HREADY_OUT, HRESP;
	logic [31:0] HRDATA;
	
//	uvm_event transfer_done; //Event for when drive transfer is finished

    //ENUM FOR TEST BEING RAN
    typedef enum logic[5:0]{
        INIT_RESET_TEST                 = 0,
        REGISTER_TRANSFER_TEST          = 7,
        SOFT_RESET_TEST                 = 8,
        SOFT_RESET_MID_TRANSFER_TEST    = 11,
        SINGLE_WRITE_TEST               = 12,
        SINGLE_READ_TEST                = 13,
        MULTI_TRANS_TEST                = 15,
        STALL_TRANSFER_TEST             = 22,
        MULTI_RESET_TEST                = 27,
        MID_RESSET_TEST                 = 28,
        ADDRESS_ERROR_TEST              = 32,
        TARGET_ERROR_INIT_TEST          = 33,
        TIMEOUT_ERROR_INIT_TEST         = 34,
        TIMEOUT_STALL_TEST              = 39,
        MID_BEAT_EN_TEST                = 41,
        WRITE_READ_READ_STALL_TEST      = 42,
        STICKY_FLAG_CLEAR               = 6'b111110,
        NONE                            = 6'b111111
    } TEST_T;

    TEST_T CURRENT_TEST;

	// Clocking block sits between DUT and classes, anything going into the DUT is output, anything coming out is input.
	clocking cb @(posedge HCLK);
		default input #1step output #2ns; //Sample all inputs before clock edge, drive outputs 2ns after clock edge
		output HWRITE, HSEL, HREADY_IN, HTRANS, HSIZE, HBURST, HADDR, HWDATA;
		input HREADY_OUT, HRESP, HRDATA;
	endclocking
	
	clocking monitor_cb @(posedge HCLK);
		default input #1step;
		input HCLK, HRESETn, HWRITE, HSEL, HREADY_IN, HTRANS, HSIZE, HBURST, HADDR, HWDATA, HREADY_OUT, HRESP, HRDATA;
	endclocking 
	
	//Defines pin directions for later modules/classes
	modport DRIVER (clocking cb, output HRESETn);
	modport MONITOR (clocking monitor_cb);

endinterface