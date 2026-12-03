////////////////////////////////////////////////////////////////////////////////////
//// Company: Texas State 
//// Engineer: Trey Fields
//// 
//// Create Date: 23.11.2026
//// Design Name: Bridge
////Module Name: AHB-APB Bridge
////Project Name: AHB-APB Bridge
//// Target Devices: 
//// Tool Versions: 
//// Description: 
//// 
//// Dependencies: 
//// 
//// Revision:
//// Revision 0.05.001 - One Bug Discovered.
//// Additional Comments: Mutation 3 has been fixed. 
//// 
////////////////////////////////////////////////////////////////////////////////////

//module ahb_apb_bridge(


////////////////////////////////////////////////////////////////////////
////Input/Output
////////////////////////////////////////////////////////////////////////
//    //Host Side
//    input logic HCLK,HRESETn,HWRITE,HSEL,HREADY_IN,
//    input logic [31:0] HADDR,HWDATA,
//    input logic [1:0] HTRANS,
//    input logic [2:0] HSIZE,HBURST,
//    output logic HREADY_OUT,HRESP,
//    output logic [31:0] HRDATA,

//    //peripheral side
//    output logic [31:0] PADDR,PWDATA,
//    output logic PSEL,PENABLE,PWRITE, PRESETn,
//    input logic [31:0] PRDATA,
//    input logic PREADY,PSLVERR
//    );  
   
//    ////////////////////////////////////////////////////////
//    // AHB HTRANS Encodings
//    ////////////////////////////////////////////////////////
//    localparam logic [1:0] HTRANS_IDLE   = 2'b00;
//    localparam logic [1:0] HTRANS_BUSY   = 2'b01;
//    localparam logic [1:0] HTRANS_NONSEQ = 2'b10;
//    localparam logic [1:0] HTRANS_SEQ    = 2'b11;
    
//	//Internal enums for waveform simplicity --Ks
//	typedef enum logic [1:0] {
//		HT_IDLE 	= 2'b00,
//		HT_BUSY 	= 2'b01,
//		HT_NONSEQ 	= 2'b10,
//		HT_SEQ 		= 2'b11
//		} HT_ENUM_T;
//	typedef enum logic [2:0] {
//	   HS_BYTE         = 3'b000,
//	   HS_HALFWORD     = 3'b001,
//	   HS_WORD         = 3'b010,
//	   HS_DOUBLEWORD   = 3'b011
//	   } HS_ENUM_T;
//	typedef enum logic [2:0] {
//	   HB_SINGLE   = 3'b000,
//	   HB_INCR     = 3'b001,
//	   HB_INCR4    = 3'b011,
//	   HB_INCR8    = 3'b101,
//	   HB_INCR16   = 3'b111
//	   } HB_ENUM_T;
	
//	//Declaration of Internal enums --Ks
//	HT_ENUM_T ENUMED_HTRANS;
//	HS_ENUM_T ENUMED_HSIZE;
//	HB_ENUM_T ENUMED_HBURST;
	
//	assign ENUMED_HTRANS = HT_ENUM_T'(HTRANS);
//	assign ENUMED_HSIZE  = HS_ENUM_T'(HSIZE);
//	assign ENUMED_HBURST = HB_ENUM_T'(HBURST);
	
//    //Bridge FSM State Definition 
//    typedef enum logic [1:0] {
//        IDLE,
//        APB_SETUP,
//        APB_ACCESS
//        } state_t;
        
//        state_t state, next_state;
    
//    logic   [31:0]  addr_reg;
//    logic   [31:0]  wdata_reg;
//    logic           write_reg;
//    logic   [2:0]   burst_reg;
//    logic   [4:0]   wait_count, timeout_last;
//    logic           timeout_hit;
    
//    logic   [4:0]   beat_count;
//    logic   [3:0]   req_beat;
//    logic   [3:0]   beat_reg;
//    logic           long_seq;
    
//    assign  long_seq    =   (HTRANS == HTRANS_SEQ) && 
//                            (beat_count == 5'h10);
                            
//    assign  req_beat    =
//                        (HTRANS == HTRANS_NONSEQ)   ? 4'h0 :
//                        long_seq                    ? 4'hf : 
//                        beat_count[3:0];
                        
    
    
    
//    //////////////////////////////////////////////////////////
//    // Bridge Register
//    //////////////////////////////////////////////////////////
//    logic [31:0] ctrl_reg,error_addr_reg,error_info_reg;
//    assign timeout_last = {ctrl_reg[6:4],2'b01};
//    assign timeout_hit = (state == APB_ACCESS) && ctrl_reg[7] && !PREADY && (wait_count == timeout_last);
//    //Sticky Flags
//    logic err_int, timeout_err, target_err, addr_err;
    
//    //////////////////////////////////////////////////////////
//    // Error Class Encodings
//    //////////////////////////////////////////////////////////
    
//    logic [1:0] ERR_NONE    = 2'b00;
//    logic [1:0] ERR_ADDR    = 2'b01;
//    logic [1:0] ERR_TIMEOUT = 2'b10;
//    logic [1:0] ERR_TARGET  = 2'b11;
    
//    //////////////////////////////////////////////////////////
//    // Request and Address Decode
//    //////////////////////////////////////////////////////////
    
//    logic request_valid, address_valid, register_select;
    
//    assign request_valid = HSEL && HREADY_IN && ((HTRANS == HTRANS_NONSEQ) || (HTRANS == HTRANS_SEQ));
    
//    assign address_valid = (HADDR <= 32'h0000_0fff);
    
//    assign register_select = 
//    (HADDR == 32'h0000_0f00) ||  // CTRL
//    (HADDR == 32'h0000_0f04) ||  // STATUS
//    (HADDR == 32'h0000_0f08) ||  // ERROR_ADDR
//    (HADDR == 32'h0000_0f0c);    // ERROR_INFO
    
//    logic register_write;
//    logic soft_reset;
//    logic address_error_event;
//    logic target_error_event;
    
//    assign register_write = (state == IDLE) && request_valid && register_select && HWRITE;
//    assign soft_reset = request_valid && register_select && HWRITE && (HADDR == 32'h0000_0f00) && HWDATA[1];
//    assign address_error_event  =   (state == IDLE) && request_valid && ctrl_reg[0] && !register_select && (!address_valid || long_seq);
//    assign target_error_event   =   (state == APB_ACCESS) && PREADY && PSLVERR;
    
//    logic [31:0] status_value;
    
//    assign status_value = {
//        24'b0,          //Reserve Bits 31-8
//        err_int,        //Bit 7
//        timeout_err,    //Bit 6
//        target_err,     //Bit 5
//        addr_err,       //Bit 4
//        2'b0,           //Reserve Bits 3 & 2
//        (state != IDLE),//Busy Bit 1
//        (state == IDLE) //READY, bit 0
//    };
//    //////////////////////////////////////////////////////////
//    // Bridge Register Reset and Writes
//    //////////////////////////////////////////////////////////
    
//    always_ff @(posedge HCLK or negedge HRESETn)
//        if(!HRESETn)begin
//            ctrl_reg        <= 32'h0000_0071;
//            error_addr_reg  <= 32'b0;
//            error_info_reg  <= 32'b0;
            
//            err_int         <= 1'b0;
//            timeout_err     <= 1'b0;
//            target_err      <= 1'b0;
//            addr_err        <= 1'b0;
//        end
//        else if(soft_reset) begin
//            //keep CTRL Config
//            error_addr_reg  <= 32'b0;
//            error_info_reg  <= 32'b0;
            
//            err_int     <= 1'b0;
//            timeout_err <= 1'b0;
//            target_err  <= 1'b0;
//            addr_err    <= 1'b0;
//        end
//        else if (register_write)
//            case (HADDR)
//                32'h0000_0f00:ctrl_reg <= HWDATA & 32'h0000_00f9;
//                32'h0000_0f04: begin
//                    err_int     <= err_int      & ~HWDATA[7];
//                    timeout_err <= timeout_err  & ~HWDATA[6];
//                    target_err  <= target_err   & ~HWDATA[5];
//                    addr_err    <= addr_err     & ~HWDATA[4];
//                    end
//            endcase
//        else if (address_error_event) begin
//            addr_err       <= 1'b1;
//            error_addr_reg <= HADDR;
//            error_info_reg <= {
//                24'b0,
//                req_beat,
//                1'b0,
//                HWRITE,
//                ERR_ADDR
//            };
        
//            if (ctrl_reg[3])
//                err_int <= 1'b1;
//        end
    
//        else if (timeout_hit) begin
//            timeout_err    <= 1'b1;
//            error_addr_reg <= addr_reg;
//            error_info_reg <= {
//                24'b0,
//                beat_reg,
//                1'b0,
//                write_reg,
//                ERR_TIMEOUT
//            };
    
//        if (ctrl_reg[3])
//            err_int <= 1'b1;
//    end
    
//    else if (target_error_event) begin
//        target_err     <= 1'b1;
//        error_addr_reg <= addr_reg;
//        error_info_reg <= {
//            24'b0,
//            beat_reg,
//            1'b0,
//            write_reg,
//            ERR_TARGET
//        };
    
//        if (ctrl_reg[3])
//            err_int <= 1'b1;
//    end
            
            
//    //////////////////////////////////////////////////////////
//    // State Register Default
//    //////////////////////////////////////////////////////////
    
//    always_ff @(posedge HCLK or negedge HRESETn) 
//        if (!HRESETn)
//            state <= IDLE;
//        else if (soft_reset)
//            state <= IDLE;
//        else
//            state <= next_state;
    
//    //////////////////////////////////////////////////////////
//    //Next-State Logic
//    //////////////////////////////////////////////////////////
    
//    always_comb 
//    begin

//    // Default: remain in current state
//    next_state = state;

//    case (state)

//        IDLE: 
//            if (request_valid && address_valid && !register_select && ctrl_reg[0])
//                next_state = APB_SETUP;
        

//        APB_SETUP: 
//            next_state = APB_ACCESS;
        

//        APB_ACCESS:
//            if (PREADY || timeout_hit)
//                next_state = IDLE;

//        default: 
//            next_state = IDLE;
        

//    endcase
//    end
    
//    //////////////////////////////////////////////////////////
//    //Transaction Capture and Peripheral Reset
//    //////////////////////////////////////////////////////////
    
//    always_ff @(posedge HCLK or negedge HRESETn) begin

//        if (!HRESETn) begin
//            addr_reg    <= 32'b0;
//            wdata_reg   <= 32'b0;
//            write_reg   <= 1'b0;
//            PRESETn     <= 1'b0;
//            beat_reg    <= 4'h0;
//            burst_reg   <= 3'b0;
//        end
//        else if (soft_reset) begin
//            addr_reg  <= 32'b0;
//            wdata_reg <= 32'b0;
//            write_reg <= 1'b0;
//            burst_reg <= 3'b0;
//            beat_reg  <= 4'b0;
//            PRESETn   <= 1'b1;
//        end
//        else begin 
//            PRESETn <= 1'b1;
            
//            if ((state == IDLE) && request_valid && address_valid && !register_select && ctrl_reg[0] && !long_seq)
//            begin
//                burst_reg   <= HBURST;
//                addr_reg    <= HADDR;
//                wdata_reg   <= HWDATA;
//                write_reg   <= HWRITE;
//                beat_reg    <= req_beat;
//            end
//        end 
//    end
    
//    ///////////////////////////////////////////////////////////
//    // Sequence Beat Tracking
//    ///////////////////////////////////////////////////////////
    
//    always_ff @(posedge HCLK or negedge HRESETn)
//        if(!HRESETn)
//            beat_count <= 5'h0;
//        else if (soft_reset)
//            beat_count <= 5'h0;
//        else if ((state == IDLE) && HSEL && HREADY_IN)
//            if ((HTRANS == HTRANS_IDLE) || (HTRANS == HTRANS_BUSY))
//                beat_count <= 5'h0;
//            else if (request_valid && !register_select && ctrl_reg[0])
//                if (HTRANS == HTRANS_NONSEQ)
//                    beat_count <= 5'h1;
//                else if (beat_count < 5'h10)
//                    beat_count <= beat_count + 5'h1;
        
    
//    ///////////////////////////////////////////////////////////
//    // Timeout Counter
//    ///////////////////////////////////////////////////////////
    
//    always_ff @(posedge HCLK or negedge HRESETn)
        
//        if (!HRESETn)
//            wait_count <= 5'd0;          
        
//        else if(soft_reset || !ctrl_reg[7] || timeout_hit || (state != APB_ACCESS) || PREADY)
//            wait_count <= 5'd0;
        
//        else if (!timeout_hit)
//            wait_count <= wait_count + 5'h1;
    
//    //////////////////////////////////////////////////////////
//    // APB Output Logic
//    //////////////////////////////////////////////////////////
    
//    always_comb begin
//    // Captured AHB transaction becomes APB transaction
//    PADDR  = addr_reg;
//    PWDATA = wdata_reg;
//    PWRITE = write_reg;

//    // Default APB control signals
//    {PSEL,PENABLE}= {1'b0,1'b0};

//    case (state)

//        APB_SETUP:
//            {PSEL,PENABLE}= {1'b1,1'b0};

//        APB_ACCESS:
//            {PSEL,PENABLE}= {1'b1,1'b1};

//        default:
//            {PSEL,PENABLE}= {1'b0,1'b0};

//    endcase
//    end
    
//    ///////////////////////////////////////////////////////////
//    // AHB Response Logic
//    ///////////////////////////////////////////////////////////
    
//    always_comb begin

//    // Default AHB outputs
//    HREADY_OUT = 1'b1;
//    HRESP      = 1'b0;
//    HRDATA     = 32'b0;

//    case (state)

//        IDLE: begin
//            HREADY_OUT = 1'b1;
            
//            if (address_error_event)
//            HRESP = 1'b1;
            
//            if (request_valid && register_select && !HWRITE)
//                case (HADDR)
//                    32'h0000_0f00: HRDATA = ctrl_reg;
//                    32'h0000_0f04: HRDATA = status_value;
//                    32'h0000_0f08: HRDATA = error_addr_reg;
//                    32'h0000_0f0c: HRDATA = error_info_reg;
//                    default: HRDATA = 32'b0;
//                endcase
//            end

//        APB_SETUP:
//            HREADY_OUT = 1'b0;

//        APB_ACCESS: begin
//            HREADY_OUT = PREADY || timeout_hit;

//            if (PREADY) begin
//                HRESP = PSLVERR;
//                if (!write_reg)
//                    HRDATA = PRDATA;
//            end
//            else if (timeout_hit)
//                HRESP = 1'b1;
//        end
            
//        default:
//            HREADY_OUT = 1'b1;

//    endcase
//    end
    
//endmodule

//////////////////////////////////////////////////////////////////////////////////
// Company: Texas State 
// Engineer: Trey Fields
// 
// Create Date: 23.11.2026
// Design Name: Bridge
//Module Name: AHB-APB Bridge
//Project Name: AHB-APB Bridge
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.05.111 - Discovered Bugs: 3 Defects: 1
// 
//////////////////////////////////////////////////////////////////////////////////

module ahb_apb_bridge(


//////////////////////////////////////////////////////////////////////
//Input/Output
//////////////////////////////////////////////////////////////////////
    //Host Side
    input logic HCLK,HRESETn,HWRITE,HSEL,HREADY_IN,
    input logic [31:0] HADDR,HWDATA,
    input logic [1:0] HTRANS,
    input logic [2:0] HSIZE,HBURST,
    output logic HREADY_OUT,HRESP,
    output logic [31:0] HRDATA,

    //peripheral side
    output logic [31:0] PADDR,PWDATA,
    output logic PSEL,PENABLE,PWRITE, PRESETn,
    input logic [31:0] PRDATA,
    input logic PREADY,PSLVERR
    );  
   
    ////////////////////////////////////////////////////////
    // AHB HTRANS Encodings
    ////////////////////////////////////////////////////////
    localparam logic [1:0] HTRANS_IDLE   = 2'b00;
    localparam logic [1:0] HTRANS_BUSY   = 2'b01;
    localparam logic [1:0] HTRANS_NONSEQ = 2'b10;
    localparam logic [1:0] HTRANS_SEQ    = 2'b11;
    
	//Internal enums for waveform simplicity --Ks
	typedef enum logic [1:0] {
		HT_IDLE 	= 2'b00,
		HT_BUSY 	= 2'b01,
		HT_NONSEQ 	= 2'b10,
		HT_SEQ 		= 2'b11
		} HT_ENUM_T;
	typedef enum logic [2:0] {
	   HS_BYTE         = 3'b000,
	   HS_HALFWORD     = 3'b001,
	   HS_WORD         = 3'b010,
	   HS_DOUBLEWORD   = 3'b011
	   } HS_ENUM_T;
	typedef enum logic [2:0] {
	   HB_SINGLE   = 3'b000,
	   HB_INCR     = 3'b001,
	   HB_INCR4    = 3'b011,
	   HB_INCR8    = 3'b101,
	   HB_INCR16   = 3'b111
	   } HB_ENUM_T;
	
	//Declaration of Internal enums --Ks
	HT_ENUM_T ENUMED_HTRANS;
	HS_ENUM_T ENUMED_HSIZE;
	HB_ENUM_T ENUMED_HBURST;
	
	assign ENUMED_HTRANS = HT_ENUM_T'(HTRANS);
	assign ENUMED_HSIZE  = HS_ENUM_T'(HSIZE);
	assign ENUMED_HBURST = HB_ENUM_T'(HBURST);
	
    //Bridge FSM State Definition 
    typedef enum logic [1:0] {
        IDLE,
        APB_SETUP,
        APB_ACCESS
        } state_t;
        
        state_t state, next_state;
    
    logic   [31:0]  addr_reg;
    logic   [31:0]  wdata_reg;
    logic           write_reg;
    logic   [2:0]   burst_reg;
    logic   [4:0]   wait_count, timeout_last;
    logic           timeout_hit;
    
    logic   [4:0]   beat_count;
    logic   [3:0]   req_beat;
    logic   [3:0]   beat_reg;
    logic           long_seq;
    
    assign  long_seq    =   (HTRANS == HTRANS_SEQ) && 
                            (beat_count == 5'h10);
                            
    assign  req_beat    =
                        (HTRANS == HTRANS_NONSEQ)   ? 4'h0 :
                        long_seq                    ? 4'hf : 
                        beat_count[3:0];
                        
    
    
    
    //////////////////////////////////////////////////////////
    // Bridge Register
    //////////////////////////////////////////////////////////
    logic [31:0] ctrl_reg,error_addr_reg,error_info_reg;
    assign timeout_last = {ctrl_reg[6:4],2'b01};
    assign timeout_hit = (state == APB_ACCESS) && ctrl_reg[7] && !PREADY && (wait_count == timeout_last);
    //Sticky Flags
    logic err_int, timeout_err, target_err, addr_err;
    
    //////////////////////////////////////////////////////////
    // Error Class Encodings
    //////////////////////////////////////////////////////////
    
    logic [1:0] ERR_NONE    = 2'b00;
    logic [1:0] ERR_ADDR    = 2'b01;
    logic [1:0] ERR_TIMEOUT = 2'b10;
    logic [1:0] ERR_TARGET  = 2'b11;
    
    //////////////////////////////////////////////////////////
    // Request and Address Decode
    //////////////////////////////////////////////////////////
    
    logic request_valid, address_valid, register_select;
    
    assign request_valid = HRESETn && HSEL && HREADY_IN && ((HTRANS == HTRANS_NONSEQ) || (HTRANS == HTRANS_SEQ));
    
    assign address_valid = (HADDR <= 32'h0000_0fff);
    
    assign register_select = 
    (HADDR == 32'h0000_0f00) ||  // CTRL
    (HADDR == 32'h0000_0f04) ||  // STATUS
    (HADDR == 32'h0000_0f08) ||  // ERROR_ADDR
    (HADDR == 32'h0000_0f0c);    // ERROR_INFO
    
    logic register_write;
    logic soft_reset;
    logic address_error_event;
    logic target_error_event;
    
    assign register_write = (state == IDLE) && request_valid && register_select && HWRITE;
    assign soft_reset = request_valid && register_select && HWRITE &&(HADDR == 32'h0000_0f00) && HWDATA[1];
    assign address_error_event  =   (state == IDLE) && request_valid && ctrl_reg[0] && !register_select && (!address_valid || long_seq);
    assign target_error_event   =   (state == APB_ACCESS) && PREADY && PSLVERR;
    
    logic [31:0] status_value;
    
    assign status_value = {
        24'b0,          //Reserve Bits 31-8
        err_int,        //Bit 7
        timeout_err,    //Bit 6
        target_err,     //Bit 5
        addr_err,       //Bit 4
        2'b0,           //Reserve Bits 3 & 2
        (state != IDLE),//Busy Bit 1
        (state == IDLE) //READY, bit 0
    };
    //////////////////////////////////////////////////////////
    // Bridge Register Reset and Writes
    //////////////////////////////////////////////////////////
    
    always_ff @(posedge HCLK or negedge HRESETn)
        if(!HRESETn)begin
            ctrl_reg        <= 32'h0000_0071;
            error_addr_reg  <= 32'b0;
            error_info_reg  <= 32'b0;
            
            err_int         <= 1'b0;
            timeout_err     <= 1'b0;
            target_err      <= 1'b0;
            addr_err        <= 1'b0;
        end
        else if(soft_reset) begin
            //keep CTRL Config
            error_addr_reg  <= 32'b0;
            error_info_reg  <= 32'b0;
            
            err_int     <= 1'b0;
            timeout_err <= 1'b0;
            target_err  <= 1'b0;
            addr_err    <= 1'b0;
        end
        else if (register_write)
            case (HADDR)
                32'h0000_0f00:ctrl_reg <= HWDATA & 32'h0000_00f9;
                32'h0000_0f04: begin
                    err_int     <= err_int      & ~HWDATA[7];
                    timeout_err <= timeout_err  & ~HWDATA[6];
                    target_err  <= target_err   & ~HWDATA[5];
                    addr_err    <= addr_err     & ~HWDATA[4];
                    end
            endcase
        else if (address_error_event) begin
            addr_err       <= 1'b1;
            error_addr_reg <= HADDR;
            error_info_reg <= {
                24'b0,
                req_beat,
                1'b0,
                HWRITE,
                ERR_ADDR
            };
        
            if (ctrl_reg[3])
                err_int <= 1'b1;
        end
    
        else if (timeout_hit) begin
            timeout_err    <= 1'b1;
            error_addr_reg <= addr_reg;
            error_info_reg <= {
                24'b0,
                beat_reg,
                1'b0,
                write_reg,
                ERR_TIMEOUT
            };
    
        if (ctrl_reg[3])
            err_int <= 1'b1;
    end
    
    else if (target_error_event) begin
        target_err     <= 1'b1;
        error_addr_reg <= addr_reg;
        error_info_reg <= {
            24'b0,
            beat_reg,
            1'b0,
            write_reg,
            ERR_TARGET
        };
    
        if (ctrl_reg[3])
            err_int <= 1'b1;
    end
            
            
    //////////////////////////////////////////////////////////
    // State Register Default
    //////////////////////////////////////////////////////////
    
    always_ff @(posedge HCLK or negedge HRESETn) 
        if (!HRESETn)
            state <= IDLE;
        else if (soft_reset)
            state <= IDLE;
        else
            state <= next_state;
    
    //////////////////////////////////////////////////////////
    //Next-State Logic
    //////////////////////////////////////////////////////////
    
    always_comb 
    begin

    // Default: remain in current state
    next_state = state;

    case (state)

        IDLE: 
            if (request_valid && address_valid && !register_select && ctrl_reg[0] && !long_seq)
                next_state = APB_SETUP;
        

        APB_SETUP: 
            next_state = APB_ACCESS;
        

        APB_ACCESS:
            if (PREADY || timeout_hit)
                next_state = IDLE;

        default: 
            next_state = IDLE;
        

    endcase
    end
    
    //////////////////////////////////////////////////////////
    //Transaction Capture and Peripheral Reset
    //////////////////////////////////////////////////////////
    
    always_ff @(posedge HCLK or negedge HRESETn) begin

        if (!HRESETn) begin
            addr_reg    <= 32'b0;
            wdata_reg   <= 32'b0;
            write_reg   <= 1'b0;
            PRESETn     <= 1'b0;
            beat_reg    <= 4'h0;
            burst_reg   <= 3'b0;
        end
        else if (soft_reset) begin
            addr_reg  <= 32'b0;
            wdata_reg <= 32'b0;
            write_reg <= 1'b0;
            burst_reg <= 3'b0;
            beat_reg  <= 4'b0;
            PRESETn   <= 1'b1;
        end
        else begin 
            PRESETn <= 1'b1;
            
            if ((state == IDLE) && request_valid && address_valid && !register_select && ctrl_reg[0] && !long_seq)
            begin
                burst_reg   <= HBURST;
                addr_reg    <= HADDR;
                wdata_reg   <= HWDATA;
                write_reg   <= HWRITE;
                beat_reg    <= req_beat;
            end
        end 
    end
    
    ///////////////////////////////////////////////////////////
    // Sequence Beat Tracking
    ///////////////////////////////////////////////////////////
    
    always_ff @(posedge HCLK or negedge HRESETn)
        if(!HRESETn)
            beat_count <= 5'h0;
        else if (soft_reset)
            beat_count <= 5'h0;
        else if ((state == IDLE) && HSEL && HREADY_IN)
            if ((HTRANS == HTRANS_IDLE) || (HTRANS == HTRANS_BUSY))
                beat_count <= 5'h0;
            else if (request_valid && !register_select && ctrl_reg[0])
                if (HTRANS == HTRANS_NONSEQ)
                    beat_count <= 5'h1;
                else if (beat_count < 5'h10)
                    beat_count <= beat_count + 5'h1;
        
    
    ///////////////////////////////////////////////////////////
    // Timeout Counter
    ///////////////////////////////////////////////////////////
    
    always_ff @(posedge HCLK or negedge HRESETn)
        
        if (!HRESETn)
            wait_count <= 5'd0;          
        
        else if(!ctrl_reg[7] || timeout_hit || (state != APB_ACCESS) || PREADY)
            wait_count <= 5'd0;
        
        else if (!timeout_hit)
            wait_count <= wait_count + 5'h1;
    
    //////////////////////////////////////////////////////////
    // APB Output Logic
    //////////////////////////////////////////////////////////
    
    always_comb begin
    // Captured AHB transaction becomes APB transaction
    PADDR  = addr_reg;
    PWDATA = wdata_reg;
    PWRITE = write_reg;

    // Default APB control signals
    {PSEL,PENABLE}= {1'b0,1'b0};

    case (state)

        APB_SETUP:
            {PSEL,PENABLE}= {1'b1,1'b0};

        APB_ACCESS:
            {PSEL,PENABLE}= {1'b1,1'b1};

        default:
            {PSEL,PENABLE}= {1'b0,1'b0};

    endcase
    end
    
    ///////////////////////////////////////////////////////////
    // AHB Response Logic
    ///////////////////////////////////////////////////////////
    
    always_comb begin

    // Default AHB outputs
    HREADY_OUT = 1'b1;
    HRESP      = 1'b0;
    HRDATA     = 32'b0;

    case (state)

        IDLE: begin
            HREADY_OUT = 1'b1;
            
            if (address_error_event)
            HRESP = 1'b1;
            
            if (request_valid && register_select && !HWRITE)
                case (HADDR)
                    32'h0000_0f00: HRDATA = ctrl_reg;
                    32'h0000_0f04: HRDATA = status_value;
                    32'h0000_0f08: HRDATA = error_addr_reg;
                    32'h0000_0f0c: HRDATA = error_info_reg;
                    default: HRDATA = 32'b0;
                endcase
            end

        APB_SETUP:
            HREADY_OUT = 1'b0;

        APB_ACCESS: begin
            HREADY_OUT = PREADY || timeout_hit;

            if (PREADY) begin
                HRESP = PSLVERR;
                if (!write_reg)
                    HRDATA = PRDATA;
            end
            else if (timeout_hit)
                HRESP = 1'b1;
        end
            
        default:
            HREADY_OUT = 1'b1;

    endcase
    end
    
endmodule